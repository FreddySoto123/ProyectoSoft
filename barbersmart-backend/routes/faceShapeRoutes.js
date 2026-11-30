// routes/faceShapeRoutes.js
// Detección automática de la forma del rostro.
// El servicio de detección original (Flask) no forma parte del repositorio,
// así que por ahora el endpoint responde 501 y la app pide elegir la forma
// manualmente.
const express = require('express');

const router = express.Router();

router.post('/detect', (req, res) => {
  res.status(501).json({
    error:
      'La detección automática todavía no está disponible. Elige la forma de tu rostro manualmente.',
  });
});

module.exports = router;
