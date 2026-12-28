import { defineConfig } from 'vitest/config';

// Rules tests run inside `firebase emulators:exec`, which sets
// FIRESTORE_EMULATOR_HOST. They are excluded from the default `npm test`.
export default defineConfig({
  test: {
    include: ['test/rules/**/*.test.ts'],
    environment: 'node',
    testTimeout: 30_000,
    hookTimeout: 60_000,
    fileParallelism: false,
  },
});
