// Stub para la web: módulos nativos (archivos, galería) que no existen en el navegador.
const noDisponible = () => Promise.reject(new Error('No disponible en la versión web.'));
const stub = new Proxy({}, {get: (_, prop) => (prop === '__esModule' ? false : prop.endsWith && prop.endsWith('Path') ? '' : noDisponible)});
module.exports = stub;
module.exports.default = stub;
module.exports.CameraRoll = stub;
