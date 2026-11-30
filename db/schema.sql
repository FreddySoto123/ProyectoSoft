-- =============================================================
-- BarberSmart — esquema de la base de datos (PostgreSQL 14+)
--
-- Crea todas las tablas que usa el backend (barbersmart-backend).
-- Uso:   psql -d barbersmart -f db/schema.sql
-- Luego: psql -d barbersmart -f db/seed.sql   (datos de ejemplo)
--
-- Ojo: borra y vuelve a crear las tablas, así que se pierden los datos.
-- =============================================================

DROP TABLE IF EXISTS cita_servicios, citas, password_reset_tokens, estilos_corte,
  servicios, barberos, barberias, users CASCADE;

-- Actualiza updated_at en cada UPDATE
CREATE OR REPLACE FUNCTION trigger_set_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Usuarios: clientes, barberos y administradores
CREATE TABLE users (
  id            BIGSERIAL PRIMARY KEY,
  name          VARCHAR(255) NOT NULL,
  email         VARCHAR(255) NOT NULL UNIQUE,
  password      VARCHAR(255) NOT NULL,                -- hash bcrypt
  rol           VARCHAR(50)  NOT NULL DEFAULT 'Cliente'
                CHECK (rol IN ('Cliente', 'Barbero', 'Administrador')),
  telefono      VARCHAR(50),
  avatar        TEXT,                                  -- URL de la foto de perfil
  forma_rostro  VARCHAR(50),                           -- ovalado, redondo, cuadrado...
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TRIGGER set_timestamp_users BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();

-- Barberías
CREATE TABLE barberias (
  id                 BIGSERIAL PRIMARY KEY,
  nombre             VARCHAR(255) NOT NULL,
  direccion          TEXT,
  telefono_contacto  VARCHAR(50),
  email_contacto     VARCHAR(255),
  descripcion        TEXT,
  logo_url           TEXT,
  horario_apertura   TIME,
  horario_cierre     TIME,
  dias_laborales     VARCHAR(100),                     -- p. ej. "Lunes-Sábado"
  administrador_id   BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT ON UPDATE CASCADE,
  created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_barberias_administrador_id ON barberias(administrador_id);
CREATE TRIGGER set_timestamp_barberias BEFORE UPDATE ON barberias
  FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();

-- Barberos: perfil profesional de un usuario con rol 'Barbero'
CREATE TABLE barberos (
  id                       BIGSERIAL PRIMARY KEY,
  usuario_id               BIGINT NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
  barberia_id              BIGINT NOT NULL REFERENCES barberias(id) ON DELETE CASCADE ON UPDATE CASCADE,
  especialidad             VARCHAR(255),
  descripcion_profesional  TEXT,
  calificacion_promedio    NUMERIC(3,2) DEFAULT 0.00,
  activo                   BOOLEAN NOT NULL DEFAULT TRUE,
  created_at               TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at               TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_barberos_barberia_id ON barberos(barberia_id);
CREATE TRIGGER set_timestamp_barberos BEFORE UPDATE ON barberos
  FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();

-- Servicios que ofrece cada barbería
CREATE TABLE servicios (
  id                         BIGSERIAL PRIMARY KEY,
  barberia_id                BIGINT NOT NULL REFERENCES barberias(id) ON DELETE CASCADE ON UPDATE CASCADE,
  nombre                     VARCHAR(255) NOT NULL,
  descripcion                TEXT,
  duracion_estimada_minutos  INT NOT NULL CHECK (duracion_estimada_minutos > 0),
  precio                     NUMERIC(10,2) NOT NULL CHECK (precio >= 0),
  categoria                  VARCHAR(100),
  activo                     BOOLEAN NOT NULL DEFAULT TRUE,
  created_at                 TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at                 TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_servicios_barberia_id ON servicios(barberia_id);
CREATE TRIGGER set_timestamp_servicios BEFORE UPDATE ON servicios
  FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();

-- Estilos de corte para la simulación con IA
CREATE TABLE estilos_corte (
  id                   BIGSERIAL PRIMARY KEY,
  nombre               VARCHAR(255) NOT NULL,
  descripcion          TEXT,
  foto_referencia_url  TEXT,
  tags_ia              TEXT,                           -- palabras clave para el prompt
  created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_estilos_corte_nombre ON estilos_corte(nombre);
CREATE TRIGGER set_timestamp_estilos_corte BEFORE UPDATE ON estilos_corte
  FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();

-- Citas y su pago con Libélula
CREATE TABLE citas (
  id                            BIGSERIAL PRIMARY KEY,
  usuario_id                    BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  barberia_id                   BIGINT NOT NULL REFERENCES barberias(id) ON DELETE CASCADE,
  barbero_id                    BIGINT NOT NULL REFERENCES barberos(id) ON DELETE CASCADE,
  fecha                         DATE NOT NULL,
  hora                          TIME NOT NULL,
  monto_total                   NUMERIC(10,2) NOT NULL DEFAULT 0,
  estado_de_cita                VARCHAR(50) NOT NULL DEFAULT 'Pendiente',
  estado_pago                   VARCHAR(50) NOT NULL DEFAULT 'Pendiente',
  metodo_pago                   VARCHAR(100),
  fecha_pago_confirmado         TIMESTAMPTZ,
  notas_cliente                 TEXT,
  libelula_transaction_id       VARCHAR(255),
  libelula_identificador_deuda  VARCHAR(255) UNIQUE,
  libelula_payment_url          TEXT,
  libelula_qr_url               TEXT,
  libelula_invoice_url          TEXT,
  created_at                    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at                    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_citas_usuario_id ON citas(usuario_id);
CREATE INDEX idx_citas_barbero_id ON citas(barbero_id);
CREATE TRIGGER set_timestamp_citas BEFORE UPDATE ON citas
  FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();

-- Servicios incluidos en cada cita
CREATE TABLE cita_servicios (
  cita_id      BIGINT NOT NULL REFERENCES citas(id) ON DELETE CASCADE,
  servicio_id  BIGINT NOT NULL REFERENCES servicios(id) ON DELETE RESTRICT,
  PRIMARY KEY (cita_id, servicio_id)
);

-- Códigos para recuperar la contraseña (el código se guarda hasheado)
CREATE TABLE password_reset_tokens (
  email       VARCHAR(255) PRIMARY KEY,
  token       VARCHAR(255) NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
