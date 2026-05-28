/** @type {import('jest').Config} */
export default {
  testEnvironment: 'jsdom',
  roots: ['<rootDir>/test/javascript'],
  testMatch: ['**/*.test.js'],
  moduleFileExtensions: ['js'],
  collectCoverageFrom: [
    'app/javascript/**/*.js',
    '!app/javascript/application.js',
  ],
  coverageThreshold: {
    global: {
      branches: 70,
      functions: 70,
      lines: 70,
      statements: 70,
    },
  },
  setupFilesAfterEnv: ['<rootDir>/test/javascript/setup.js'],
  // Fast execution settings
  maxWorkers: '50%',
  testTimeout: 5000,
  clearMocks: true,
  resetMocks: true,
  restoreMocks: true,
};
