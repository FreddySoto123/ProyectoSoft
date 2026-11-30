-- =============================================================
-- BarberSmart — datos de ejemplo
-- Ejecutar después de db/schema.sql:  psql -d barbersmart -f db/seed.sql
--
-- Todas las cuentas de ejemplo usan la contraseña: demo1234
--   cliente@barbersmart.test   (Cliente)
--   carlos@barbersmart.test    (Barbero)
--   sofia@barbersmart.test     (Barbero)
--   miguel@barbersmart.test    (Barbero)
--   admin@barbersmart.test     (Administrador)
-- =============================================================

-- Hash bcrypt de "demo1234"
\set demo_hash '''$2b$10$/pS7QdmJuBM/YAzXXB44bOneWn2SW3W4q65R25ZqqPcq25/HTeaOO'''

INSERT INTO users (id, name, email, password, rol, telefono, forma_rostro) VALUES
  (1, 'Admin BarberSmart',   'admin@barbersmart.test',   :demo_hash, 'Administrador', '70000001', NULL),
  (2, 'Carlos López',        'carlos@barbersmart.test',  :demo_hash, 'Barbero',       '70000002', NULL),
  (3, 'Sofía Ramírez',       'sofia@barbersmart.test',   :demo_hash, 'Barbero',       '70000003', NULL),
  (4, 'Miguel Torres',       'miguel@barbersmart.test',  :demo_hash, 'Barbero',       '70000004', NULL),
  (5, 'Cliente de Prueba',   'cliente@barbersmart.test', :demo_hash, 'Cliente',       '70000005', 'ovalado');
SELECT setval('users_id_seq', (SELECT MAX(id) FROM users));

INSERT INTO barberias (id, nombre, direccion, telefono_contacto, email_contacto, descripcion,
                       horario_apertura, horario_cierre, dias_laborales, administrador_id) VALUES
  (1, 'Barbería El Filo Dorado', 'Av. 6 de Agosto 1234, Sopocachi, La Paz', '22410001', 'contacto@filodorado.test',
      'Especialistas en cortes clásicos y modernos.', '09:00', '20:00', 'Lunes-Sábado', 1),
  (2, 'Urban Cuts & Shaves', 'Calle 21 de Calacoto 8050, La Paz', '22770002', 'info@urbancuts.test',
      'Estilo urbano y las últimas tendencias en barbería.', '10:00', '21:00', 'Martes-Domingo', 1),
  (3, 'La Navaja Precisa', 'Calle Comercio 456, Centro, La Paz', '22200003', 'reservas@navajaprecisa.test',
      'Tradición y precisión en cada corte. Afeitado con navaja.', '08:30', '19:00', 'Lunes-Viernes', 1);
SELECT setval('barberias_id_seq', (SELECT MAX(id) FROM barberias));

INSERT INTO barberos (id, usuario_id, barberia_id, especialidad, descripcion_profesional, calificacion_promedio) VALUES
  (1, 2, 1, 'Cortes clásicos y fades', 'Más de 10 años de experiencia en barbería tradicional y moderna.', 4.80),
  (2, 3, 1, 'Colorimetría y estilo', 'Especialista en color y cortes que resaltan tu personalidad.', 4.60),
  (3, 4, 2, 'Diseños urbanos y afeitado', 'Creativo y meticuloso con el cabello y la barba.', 4.70);
SELECT setval('barberos_id_seq', (SELECT MAX(id) FROM barberos));

INSERT INTO servicios (barberia_id, nombre, descripcion, duracion_estimada_minutos, precio, categoria) VALUES
  (1, 'Corte Clásico Caballero', 'Corte con máquina y tijera, incluye lavado y peinado.', 45, 50.00, 'Corte'),
  (1, 'Afeitado Clásico con Navaja', 'Afeitado completo con toallas calientes y navaja.', 30, 40.00, 'Barba'),
  (1, 'Arreglo de Barba', 'Perfilado y arreglo de barba.', 20, 30.00, 'Barba'),
  (1, 'Corte Infantil', 'Corte para niños hasta 12 años.', 30, 35.00, 'Corte'),
  (2, 'Corte Moderno / Fade', 'Degradado (fade) con diseño a elección.', 60, 70.00, 'Corte'),
  (2, 'Diseño de Barba Premium', 'Diseño y tratamiento de barba con aceites.', 40, 60.00, 'Barba'),
  (2, 'Tratamiento Capilar', 'Masaje y productos para fortalecer el cabello.', 30, 50.00, 'Tratamiento'),
  (3, 'Corte a Tijera', 'Corte realizado íntegramente a tijera.', 60, 80.00, 'Corte'),
  (3, 'Afeitado Ritual', 'Afeitado de lujo con varios pasos.', 60, 90.00, 'Barba'),
  (3, 'Tinte de Cabello o Barba', 'Coloración profesional.', 45, 60.00, 'Color');

INSERT INTO estilos_corte (nombre, descripcion, tags_ia) VALUES
  ('Fade Clásico', 'Degradado suave desde muy corto en los lados hasta más largo arriba.', 'fade, clasico, corto, degradado'),
  ('Pompadour Moderno', 'Volumen arriba peinado hacia atrás y lados cortos.', 'pompadour, moderno, volumen, elegante'),
  ('Buzz Cut', 'Corte muy corto y uniforme hecho con máquina.', 'buzz cut, rapado, corto'),
  ('Texturizado Despeinado', 'Corte a capas con textura y movimiento.', 'texturizado, despeinado, capas, casual'),
  ('Undercut con Flequillo Largo', 'Lados muy cortos y flequillo largo.', 'undercut, flequillo, moderno, contraste'),
  ('Corte César', 'Corte corto con flequillo recto horizontal.', 'cesar, corto, flequillo, clasico');

-- Citas del cliente de prueba (fechas relativas a hoy)
INSERT INTO citas (id, usuario_id, barberia_id, barbero_id, fecha, hora, monto_total, estado_de_cita, estado_pago, metodo_pago, notas_cliente) VALUES
  (1, 5, 1, 1, CURRENT_DATE + 2,  '10:00', 80.00, 'Pendiente',  'Pendiente', NULL,     'Quiero el fade un poco más alto.'),
  (2, 5, 2, 3, CURRENT_DATE + 7,  '16:30', 70.00, 'Pendiente',  'Pendiente', NULL,     NULL),
  (3, 5, 1, 2, CURRENT_DATE - 10, '11:00', 50.00, 'Completada', 'Pagado',    'QR',     NULL);
SELECT setval('citas_id_seq', (SELECT MAX(id) FROM citas));

INSERT INTO cita_servicios (cita_id, servicio_id) VALUES
  (1, 1), (1, 3),
  (2, 5),
  (3, 1);
