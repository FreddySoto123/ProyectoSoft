// Stub para la web de react-native-vision-camera: en el navegador no hay cámara
// nativa, así que la app cae en sus mensajes de "cámara no disponible".
const React = require('react');
const {View} = require('react-native');

function Camera(props) {
  return React.createElement(View, {style: props.style});
}
Camera.getCameraPermissionStatus = () => 'denied';
Camera.requestCameraPermission = async () => 'denied';

module.exports = {
  Camera,
  useCameraDevices: () => [],
  useCameraDevice: () => undefined,
  useCameraPermission: () => ({hasPermission: false, requestPermission: async () => false}),
};
