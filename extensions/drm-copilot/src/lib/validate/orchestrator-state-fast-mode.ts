/**
 * Epic fast-mode predicates of the orchestrator-state validators (issue #1246).
 *
 * Purpose:
 *     Mirror the Python authority in
 *     `scripts/dev_tools/_orchestrator_state_route_gates.py`: the child fast
 *     predicate that waives the `pr_gate` and `pr-author` receipt completion
 *     requirements, and the completion error for a fast-mode checkpoint that does
 *     not opt out of per-child CI. Error strings are byte-identical to Python and
 *     PowerShell and pinned by `tests/fixtures/orchestrator_state_fast_mode/`.
 *
 * This module imports nothing, so the completion, routing, and core modules can
 * all depend on it without an import cycle.
 */

/** The `child_ci` value the child fast predicate requires (ordinal). */
export const FAST_MODE_CHILD_CI_VALUE = "integration_only";

/** Completion error for a fast-mode checkpoint whose `child_ci` is not `integration_only`. */
export const FAST_MODE_CHILD_CI_ERROR =
  "Checkpoint completion validation failed: fast_mode requires child_ci integration_only.";

/**
 * Report whether a checkpoint is a fast-mode epic child.
 *
 * @param state Checkpoint state object.
 * @returns True only when `epic_mode` and `fast_mode` are the JSON boolean true
 *     and `child_ci` is exactly the string `integration_only`.
 */
export function isChildFastMode(state: Record<string, unknown>): boolean {
  return (
    state["epic_mode"] === true &&
    state["child_ci"] === FAST_MODE_CHILD_CI_VALUE &&
    state["fast_mode"] === true
  );
}

/**
 * Reject a fast-mode epic child that does not opt out of per-child CI.
 *
 * @param state Checkpoint state object.
 * @returns The single fast-mode error when `epic_mode` and `fast_mode` are the
 *     JSON boolean true and `child_ci` is not exactly `integration_only`;
 *     otherwise an empty list.
 */
export function validateFastModeChildCi(
  state: Record<string, unknown>,
): string[] {
  if (
    state["epic_mode"] === true &&
    state["fast_mode"] === true &&
    state["child_ci"] !== FAST_MODE_CHILD_CI_VALUE
  ) {
    return [FAST_MODE_CHILD_CI_ERROR];
  }
  return [];
}
