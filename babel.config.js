module.exports = api => {
  // La versión web se compila con Expo; Android e iOS con el preset de React Native.
  const isWeb = api.caller(caller => Boolean(caller && caller.platform === 'web'));
  return {
    presets: isWeb ? ['babel-preset-expo'] : ['module:@react-native/babel-preset'],
  };
};
