import { baseConfig } from './packages/eslint-config/base.mjs';

export default [
  {
    ignores: [
      '**/coverage/**',
      '**/dist/**',
      '**/node_modules/**',
      '**/*.tsbuildinfo',
      'docs/**',
      'package-lock.json',
    ],
  },
  ...baseConfig,
];
