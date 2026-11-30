// Stub para la web de react-native-webview: muestra la página en un iframe.
const React = require('react');

function WebView({source, style}) {
  const uri = source && source.uri;
  return React.createElement('iframe', {
    src: uri,
    style: {border: 0, width: '100%', height: '100%', ...(style || {})},
    title: 'Pago',
  });
}
module.exports = {WebView, default: WebView};
