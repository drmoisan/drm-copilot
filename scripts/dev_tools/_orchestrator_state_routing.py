"""Routing and mandatory handoff invariants for orchestrator checkpoints."""

from __future__ import annotations

from typing import Any, cast

from scripts.dev_tools._orchestrator_state_issue_adoption import (
    resolve_issue_adoption,
)
from scripts.dev_tools._orchestrator_state_promotion_tools import (
    BUG_PROMOTION_ENTRY_TOOL,
    FEATURE_PROMOTION_ENTRY_TOOL,
    _resolve_promotion_entry_tools,
)
from scripts.dev_tools._orchestrator_state_route_gates import (
    FAST_MODE_CHILD_CI_ERROR,
    MANDATORY_ROUTE_PHASES,
    PR_GATE_KEYS,
    ROUTING_MATRIX_PATH,
    _missing_pr_gate_keys,
    _selected_route_id,
    _string_list,
    is_child_fast_mode,
    load_routing_matrix,
    route_requires_ci_gate,
    route_requires_pr_gate,
    validate_completion_pr_gate,
    validate_fast_mode_child_ci,
    validate_phase_completeness,
    validate_route_membership,
)

# Epic fast mode (issue #1246): the only agent receipt a fast-mode child may omit,
# and the error prefix the fast-mode corpus reader keeps from the routing errors.
FAST_MODE_WAIVED_AGENT = "pr-author"
AGENT_RECEIPT_ERROR_PREFIX = "Checkpoint missing required agent receipt: "

# Declare the module's exported surface. The route-gate and promotion-tool names
# are re-exported from their defining modules so existing callers keep importing
# them from this module unchanged; the remaining names are defined below.
__all__ = [
    "ROUTING_MATRIX_PATH",
    "PR_GATE_KEYS",
    "MANDATORY_ROUTE_PHASES",
    "load_routing_matrix",
    "_selected_route_id",
    "route_requires_pr_gate",
    "route_requires_ci_gate",
    "validate_route_membership",
    "validate_phase_completeness",
    "_missing_pr_gate_keys",
    "validate_completion_pr_gate",
    "_string_list",
    "FEATURE_PROMOTION_ENTRY_TOOL",
    "BUG_PROMOTION_ENTRY_TOOL",
    "_resolve_promotion_entry_tools",
    "_route_list",
    "_state_list",
    "_list_receipts",
    "_receipt_agents",
    "_receipt_skills",
    "_mcp_tools",
    "_validate_empty_list_field",
    "_validate_lifecycle_operations",
    "validate_routing_contract",
    "FAST_MODE_CHILD_CI_ERROR",
    "is_child_fast_mode",
    "validate_fast_mode_child_ci",
    "collect_fast_mode_completion_errors",
]


def _route_list(route: dict[str, Any], key: str) -> list[str]:
    """Read a required string-list field from one route entry."""

    value = _string_list(route.get(key))
    return [] if value is None else value


def _state_list(
    state: dict[str, Any], key: str, route_id: str, expected: list[str]
) -> list[str] | None:
    """Validate a state list against the routing matrix list."""

    value = _string_list(state.get(key))
    if value is None:
        return None
    if value != expected:
        return None
    return value


def _list_receipts(receipts: object) -> list[dict[str, Any]]:
    """Return legacy or namespaced strict receipts as typed dictionaries."""

    if isinstance(receipts, dict):
        receipts = cast("dict[str, object]", receipts).get("agents")
    if not isinstance(receipts, list):
        return []
    receipt_list = cast("list[object]", receipts)
    return [
        cast("dict[str, Any]", item) for item in receipt_list if isinstance(item, dict)
    ]


def _receipt_agents(state: dict[str, Any]) -> set[str]:
    """Collect agent names from delegation receipts."""

    agents: set[str] = set()
    for receipt in _list_receipts(state.get("delegation_receipts")):
        agent_name = receipt.get("agent_name")
        if isinstance(agent_name, str) and agent_name.strip():
            agents.add(agent_name)
    return agents


def _receipt_skills(state: dict[str, Any]) -> set[str]:
    """Collect acknowledged skill names from skill receipts."""

    skills: set[str] = set()
    receipts = state.get("skill_receipts")
    if not isinstance(receipts, list):
        return skills
    for receipt in cast("list[object]", receipts):
        if not isinstance(receipt, dict):
            continue
        receipt_map = cast("dict[str, object]", receipt)
        skill = receipt_map.get("skill")
        required = receipt_map.get("required")
        evidence = receipt_map.get("evidence")
        if (
            isinstance(skill, str)
            and skill.strip()
            and required is True
            and isinstance(evidence, str)
            and evidence.strip()
        ):
            skills.add(skill)
    return skills


def _mcp_tools(state: dict[str, Any]) -> set[str]:
    """Collect successful MCP tool receipts from checkpoint state."""

    tools: set[str] = set()
    receipts = state.get("mcp_call_receipts")
    if not isinstance(receipts, list):
        return tools
    for receipt in cast("list[object]", receipts):
        if not isinstance(receipt, dict):
            continue
        receipt_map = cast("dict[str, object]", receipt)
        tool = receipt_map.get("tool")
        ok = receipt_map.get("ok")
        evidence = receipt_map.get("evidence")
        if (
            isinstance(tool, str)
            and tool.strip()
            and ok is True
            and isinstance(evidence, str)
            and evidence.strip()
        ):
            tools.add(tool)
    return tools


def _validate_empty_list_field(state: dict[str, Any], key: str) -> list[str]:
    """Require a checkpoint field to exist as an empty list."""

    value = state.get(key)
    if not isinstance(value, list):
        return [f"Checkpoint {key} must be an empty list at completion."]
    if value:
        return [f"Checkpoint {key} must be empty at completion."]
    return []


def _validate_lifecycle_operations(state: dict[str, Any]) -> list[str]:
    """Reject lifecycle-operation records that did not use MCP."""

    operations = state.get("lifecycle_operations")
    if operations is None:
        return []
    if not isinstance(operations, list):
        return ["Checkpoint lifecycle_operations must be a list when present."]
    errors: list[str] = []
    for index, operation in enumerate(cast("list[object]", operations)):
        if not isinstance(operation, dict):
            errors.append(
                f"Checkpoint lifecycle_operations #{index} must be an object."
            )
            continue
        operation_map = cast("dict[str, object]", operation)
        if operation_map.get("surface") != "mcp":
            errors.append(
                f"Checkpoint lifecycle_operations #{index} did not use MCP surface."
            )
    return errors


def validate_routing_contract(
    state: dict[str, Any], *, routing_matrix: dict[str, Any] | None = None
) -> list[str]:
    """Validate mandatory route, handoff, skill, and MCP completion evidence."""

    matrix = routing_matrix if routing_matrix is not None else load_routing_matrix()
    raw_routes = matrix.get("routes")
    if not isinstance(raw_routes, dict):
        return ["Routing matrix missing routes object."]
    routes = cast("dict[str, object]", raw_routes)

    route_id = state.get("route_id", state.get("path_selected"))
    if not isinstance(route_id, str) or not route_id.strip():
        return ["Checkpoint route_id or path_selected must select a route."]
    raw_route = routes.get(route_id)
    if not isinstance(raw_route, dict):
        return [f"Checkpoint selected route has no routing-matrix entry: {route_id}."]
    route_map = cast("dict[str, Any]", raw_route)

    errors: list[str] = []
    required_agents = _route_list(route_map, "required_agents")
    required_skills = _route_list(route_map, "required_skills")
    # Resolve the promotion-entry MCP tool to the checkpoint's promotion type so
    # a bug-type promotion is validated against `new_potential_bug_entry` rather
    # than the matrix's feature-type `new_potential_entry`. The resolved list is
    # applied to both the exact-match check below and the receipt-presence loop
    # further down, keeping the expected tool set consistent between them.
    required_mcp_tools = _resolve_promotion_entry_tools(
        _route_list(route_map, "required_mcp_tools"), state
    )

    if _state_list(state, "required_agents", route_id, required_agents) is None:
        errors.append(
            "Checkpoint required_agents must match routing matrix for route "
            f"{route_id}."
        )
    if _state_list(state, "required_skills", route_id, required_skills) is None:
        errors.append(
            "Checkpoint required_skills must match routing matrix for route "
            f"{route_id}."
        )
    if _state_list(state, "required_mcp_tools", route_id, required_mcp_tools) is None:
        errors.append(
            "Checkpoint required_mcp_tools must match routing matrix for route "
            f"{route_id}."
        )

    actual_agents = _receipt_agents(state)
    fast_child = is_child_fast_mode(state)
    # A fast-mode epic child opens no pull request (issue #1246), so only its
    # pr-author receipt is waived; every other agent receipt is still required.
    for agent in required_agents:
        if fast_child and agent == FAST_MODE_WAIVED_AGENT:
            continue
        if agent not in actual_agents:
            errors.append(f"Checkpoint missing required agent receipt: {agent}.")

    actual_skills = _receipt_skills(state)
    for skill in required_skills:
        if skill not in actual_skills:
            errors.append(f"Checkpoint missing required skill receipt: {skill}.")

    actual_tools = _mcp_tools(state)
    # A valid issue_adoption record waives receipts that an adopted pre-existing
    # issue never exercises; any adoption error waives nothing (fail-closed).
    adoption = resolve_issue_adoption(
        state,
        route_id=route_id,
        required_mcp_tools=required_mcp_tools,
        successful_tools=actual_tools,
    )
    for tool in required_mcp_tools:
        if tool in adoption.waived_tools:
            continue
        if tool not in actual_tools:
            errors.append(f"Checkpoint missing successful MCP receipt: {tool}.")
    errors.extend(adoption.errors)

    errors.extend(_validate_empty_list_field(state, "local_execution_overrides"))
    errors.extend(_validate_empty_list_field(state, "delegation_bypasses"))
    errors.extend(_validate_lifecycle_operations(state))
    return errors


def collect_fast_mode_completion_errors(
    state: dict[str, Any], *, routing_matrix: dict[str, Any] | None = None
) -> list[str]:
    """Return the completion errors the fast-mode corpus pins (issue #1246).

    Purpose:
        Give the shared corpus `tests/fixtures/orchestrator_state_fast_mode/` one
        entry point whose output the TypeScript and PowerShell readers reproduce
        byte for byte.

    Args:
        state (dict[str, Any]): Parsed checkpoint state.
        routing_matrix (dict[str, Any] | None): Optional pre-loaded routing
            matrix forwarded to the PR-gate and routing checks.

    Returns:
        list[str]: The `pr_gate` errors, then the agent-receipt errors of the
        routing contract, then the fast-mode `child_ci` error, in that order.

    Raises:
        None.

    Side Effects:
        Reads the routing matrix from disk when `routing_matrix` is None.
    """
    errors = validate_completion_pr_gate(state, routing_matrix=routing_matrix)
    # Keep only the agent-receipt errors of the routing contract: the corpus pins
    # the pr-author waiver, not the skill, MCP, or list-field requirements.
    errors.extend(
        error
        for error in validate_routing_contract(state, routing_matrix=routing_matrix)
        if error.startswith(AGENT_RECEIPT_ERROR_PREFIX)
    )
    errors.extend(validate_fast_mode_child_ci(state))
    return errors
