// middleware/ownership.js
// Comprueba que el usuario autenticado (req.user, puesto por authMiddleware)
// solo pueda ver o modificar sus propios datos.
const pool = require('../db');

const sameId = (a, b) => String(a) === String(b);

/** El parámetro de la ruta (p. ej. :userId) debe ser el del usuario del token. */
const requireSelfParam = paramName => (req, res, next) => {
  if (!sameId(req.params[paramName], req.user.userId)) {
    return res.status(403).json({error: 'No puedes acceder a datos de otro usuario.'});
  }
  next();
};

/** Fija un campo del body con el ID del usuario del token (no se confía en el cliente). */
const bodyFieldFromToken = field => (req, res, next) => {
  req.body = req.body || {};
  req.body[field] = req.user.userId;
  next();
};

/**
 * La cita :citaId debe pertenecer al usuario autenticado.
 * quien: 'cliente' (quien reservó), 'barbero' (quien atiende) o 'participante' (cualquiera de los dos).
 */
const requireCita = quien => async (req, res, next) => {
  try {
    const {rows} = await pool.query(
      `SELECT c.usuario_id AS cliente_id, b.usuario_id AS barbero_usuario_id
         FROM citas c JOIN barberos b ON c.barbero_id = b.id
        WHERE c.id = $1`,
      [req.params.citaId],
    );
    if (rows.length === 0) {
      return res.status(404).json({error: 'Cita no encontrada.'});
    }
    const {cliente_id, barbero_usuario_id} = rows[0];
    const esCliente = sameId(cliente_id, req.user.userId);
    const esBarbero = sameId(barbero_usuario_id, req.user.userId);
    const permitido =
      (quien === 'cliente' && esCliente) ||
      (quien === 'barbero' && esBarbero) ||
      (quien === 'participante' && (esCliente || esBarbero));
    if (!permitido) {
      return res.status(403).json({error: 'Esta cita no te pertenece.'});
    }
    next();
  } catch (error) {
    console.error('OWNERSHIP: Error verificando la cita:', error.message);
    return res.status(500).json({error: 'Error interno al verificar la cita.'});
  }
};

module.exports = {requireSelfParam, bodyFieldFromToken, requireCita};
