const path = require('path');
const { getDefaultConfig } = require('@react-native/metro-config');
const { withMetroConfig } = require('react-native-monorepo-config');

const root = path.resolve(__dirname, '..');

/**
 * Metro configuration
 * https://facebook.github.io/metro/docs/configuration
 *
 * @type {import('metro-config').MetroConfig}
 */
const baseConfig = getDefaultConfig(__dirname);

// Metro / RN 0.85+ defaults to a single RegExp; react-native-monorepo-config
// spreads blockList as an array — normalize first to avoid a load-time crash.
const existingBlockList = baseConfig.resolver?.blockList;
if (existingBlockList != null && !Array.isArray(existingBlockList)) {
  baseConfig.resolver.blockList = [existingBlockList];
}

const config = withMetroConfig(baseConfig, {
  root,
  dirname: __dirname,
});

module.exports = config;
