// controllers/uploadController.js
// Sube imágenes a ImgBB desde el backend, para que la clave de ImgBB
// nunca viaje dentro de la app.
const axios = require('axios');

const IMGBB_UPLOAD_URL = 'https://api.imgbb.com/1/upload';

/**
 * Sube un buffer de imagen a ImgBB y devuelve la URL pública.
 * Lanza un error con `status` si falla.
 */
async function uploadBufferToImgBB(buffer, fileName) {
  const apiKey = process.env.IMGBB_API_KEY;
  if (!apiKey) {
    const err = new Error('El servidor no tiene configurada IMGBB_API_KEY.');
    err.status = 500;
    throw err;
  }
  const body = new URLSearchParams();
  body.append('image', buffer.toString('base64'));
  if (fileName) body.append('name', fileName);

  const response = await axios.post(`${IMGBB_UPLOAD_URL}?key=${apiKey}`, body, {
    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    maxBodyLength: Infinity,
    timeout: 30000,
  });
  const url = response.data?.data?.url;
  if (!url) {
    const err = new Error('ImgBB no devolvió la URL de la imagen.');
    err.status = 502;
    throw err;
  }
  return url;
}

// POST /api/uploads/image  (multipart/form-data, campo "image")
const uploadImage = async (req, res) => {
  if (!req.file) {
    return res.status(400).json({error: 'Falta la imagen (campo "image").'});
  }
  try {
    const url = await uploadBufferToImgBB(req.file.buffer, req.file.originalname);
    return res.status(201).json({url});
  } catch (error) {
    console.error('UPLOAD: Error al subir la imagen:', error.message);
    return res
      .status(error.status || 502)
      .json({error: 'No se pudo subir la imagen. Intenta de nuevo.'});
  }
};

module.exports = {uploadImage, uploadBufferToImgBB};
