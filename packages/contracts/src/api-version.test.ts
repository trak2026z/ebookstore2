import { describe, expect, it } from 'vitest';

import { API_BASE_PATH, isApiBasePath } from './api-version.js';

describe('API base path contract', () => {
  it('accepts the documented API base path', () => {
    expect(isApiBasePath(API_BASE_PATH)).toBe(true);
  });

  it('rejects paths outside the documented API version', () => {
    expect(isApiBasePath('/api/v2')).toBe(false);
    expect(isApiBasePath(null)).toBe(false);
  });
});
