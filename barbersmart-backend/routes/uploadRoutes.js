// routes/uploadRoutes.js
const express = require('express');
const multer = require('multer');
const {uploadImage} = require('../controllers/uploadController');

const router = express.Router();

// Las imágenes se guardan en memoria solo mientras se reenvían a ImgBB.
const upload = multer({
  storage: multer.memoryStorage(),
  limits: {fileSize: 8 * 1024 * 1024}, // 8 MB
  fileFilter: (req, file, cb) => {
    if (file.mimetype && file.mimetype.startsWith('image/')) return cb(null, true);
    cb(new Error('Solo se permiten imágenes.'));
  },
});

router.post('/image', (req, res, next) => {
  upload.single('image')(req, res, err => {
    if (err) {
      const tooBig = err.code === 'LIMIT_FILE_SIZE';
      return res
        .status(tooBig ? 413 : 400)
        .json({error: tooBig ? 'La imagen supera los 8 MB.' : err.message});
    }
    return uploadImage(req, res, next);
  });
});

module.exports = router;
