const path = require('path');

/**
 * Metro configuration
 * https://reactnative.dev/docs/metro
 *
 * - Android / iOS (react-native run-android): configuración por defecto de React Native.
 * - Web (npm run web, usa Expo): configuración de Expo, y los módulos que solo
 *   existen en el celular (cámara, archivos) se reemplazan por stubs.
 */
const isExpoCli = process.argv.some(arg => /[\\/](@expo[\\/]cli|expo)[\\/]/.test(arg));

if (isExpoCli) {
  const {getDefaultConfig} = require('@expo/metro-config');
  const config = getDefaultConfig(__dirname);

  const webStubs = {
    'react-native-vision-camera': 'vision-camera.js',
    'react-native-fs': 'empty.js',
    '@react-native-camera-roll/camera-roll': 'empty.js',
    'react-native-permissions': 'permissions.js',
    'react-native-webview': 'webview.js',
    'react-native-vector-icons/MaterialIcons': 'material-icons.js',
    'react-native-vector-icons/MaterialCommunityIcons': 'material-community-icons.js',
  };
  const defaultResolve = config.resolver.resolveRequest;
  config.resolver.resolveRequest = (context, moduleName, platform) => {
    if (platform === 'web' && webStubs[moduleName]) {
      return {
        type: 'sourceFile',
        filePath: path.join(__dirname, 'web', 'stubs', webStubs[moduleName]),
      };
    }
    return defaultResolve
      ? defaultResolve(context, moduleName, platform)
      : context.resolveRequest(context, moduleName, platform);
  };
  module.exports = config;
} else {
  const {getDefaultConfig, mergeConfig} = require('@react-native/metro-config');
  module.exports = mergeConfig(getDefaultConfig(__dirname), {});
}
