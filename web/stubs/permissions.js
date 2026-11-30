// Stub para la web de react-native-permissions.
const RESULTS = {UNAVAILABLE: 'unavailable', DENIED: 'denied', LIMITED: 'limited', GRANTED: 'granted', BLOCKED: 'blocked'};
const deep = new Proxy({}, {get: () => deep, has: () => true});
module.exports = {
  RESULTS,
  PERMISSIONS: {ANDROID: deep, IOS: deep},
  check: async () => RESULTS.UNAVAILABLE,
  request: async () => RESULTS.UNAVAILABLE,
};
