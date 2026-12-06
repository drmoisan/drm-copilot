export const REGISTERED_HANDOFF_OPERATIONS = [
  "validate_orchestration_artifacts",
  "resolve_orchestration_topology",
  "resolve_provider_routing",
  "transition_prepared_orchestration",
] as const;

export type RegisteredHandoffOperation =
  (typeof REGISTERED_HANDOFF_OPERATIONS)[number];

export interface SemanticMcpIdentity {
  readonly semanticId: `drm-harness.${RegisteredHandoffOperation}`;
  readonly server: "drm-harness";
  readonly operation: RegisteredHandoffOperation;
  readonly transportId: string;
}

const MCP_TRANSPORT_ID = /^mcp__([a-z0-9_-]+)__([a-z0-9_]+)$/;
const SERVER_ALIASES = new Set(["drm-harness", "drm_harness"]);

function isRegisteredOperation(
  value: string,
): value is RegisteredHandoffOperation {
  return REGISTERED_HANDOFF_OPERATIONS.some((operation) => operation === value);
}

export function parseSemanticMcpIdentity(
  transportId: string,
): SemanticMcpIdentity | null {
  const match = MCP_TRANSPORT_ID.exec(transportId);
  const server = match?.[1];
  const operation = match?.[2];
  if (
    server === undefined ||
    operation === undefined ||
    !SERVER_ALIASES.has(server) ||
    !isRegisteredOperation(operation)
  ) {
    return null;
  }
  return {
    semanticId: `drm-harness.${operation}`,
    server: "drm-harness",
    operation,
    transportId,
  };
}

export function isExactSemanticMcpOperation(
  transportId: string,
  expectedOperation: RegisteredHandoffOperation,
): boolean {
  return parseSemanticMcpIdentity(transportId)?.operation === expectedOperation;
}
