// routes/appointmentRoutes.js
const express = require('express');
const router = express.Router();
const authMiddleware = require('../middleware/authMiddleware');
const {
  requireSelfParam,
  bodyFieldFromToken,
  requireCita,
} = require('../middleware/ownership');

const {
  createAppointment,
  getUserAppointments,
  getBarberAppointments,
  updateAppointmentStatusByBarber,
  getLibelulaPaymentUrlForAppointment,
  libelulaPaymentCallback,
  confirmManualPaymentByBarber,
  cancelAppointmentByClient,
} = require('../controllers/appointmentController');

// Webhook de Libélula: lo llama la pasarela de pagos, no la app, así que no lleva token.
router.post('/libelula-callback', libelulaPaymentCallback);
router.get('/libelula-callback', libelulaPaymentCallback);

// Todas las demás rutas requieren un token válido (Authorization: Bearer <token>).
router.use(authMiddleware);

// POST /api/appointments - El cliente crea una cita (el cliente es siempre el del token)
router.post('/', bodyFieldFromToken('usuario_id'), createAppointment);

// GET /api/appointments/user/:userId - Citas del cliente autenticado
router.get('/user/:userId', requireSelfParam('userId'), getUserAppointments);

// GET /api/appointments/barber/:barberUserId - Citas del barbero autenticado
router.get(
  '/barber/:barberUserId',
  requireSelfParam('barberUserId'),
  getBarberAppointments,
);

// PUT /api/appointments/:citaId/status - El barbero de la cita cambia su estado
router.put('/:citaId/status', requireCita('barbero'), updateAppointmentStatusByBarber);

// POST /api/appointments/:citaId/request-payment-url - El cliente pide la URL de pago
router.post(
  '/:citaId/request-payment-url',
  requireCita('cliente'),
  getLibelulaPaymentUrlForAppointment,
);

// PUT /api/appointments/:citaId/confirm-manual-payment - El barbero confirma un pago en efectivo
router.put(
  '/:citaId/confirm-manual-payment',
  requireCita('barbero'),
  confirmManualPaymentByBarber,
);

// PUT /api/appointments/:citaId/cancel-by-client - El cliente cancela su cita
router.put(
  '/:citaId/cancel-by-client',
  requireCita('cliente'),
  bodyFieldFromToken('userId'),
  cancelAppointmentByClient,
);

module.exports = router;
