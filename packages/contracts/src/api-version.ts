export const API_BASE_PATH = '/api/v1' as const;

export type ApiBasePath = typeof API_BASE_PATH;

export function isApiBasePath(value: unknown): value is ApiBasePath {
  return value === API_BASE_PATH;
}
