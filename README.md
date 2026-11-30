# BarberSmart

Aplicación móvil para **reservar citas en barberías**, con **pago en línea** y una **simulación de cortes con IA** que muestra cómo te quedaría un estilo antes de hacértelo.

Tiene dos tipos de usuario: el **cliente**, que reserva, paga y prueba cortes, y el **barbero**, que gestiona las citas que le asignan.

<p>
  <img src="docs/screenshots/01-login.png" width="190" alt="Inicio de sesión">
  <img src="docs/screenshots/02-inicio-cliente.png" width="190" alt="Inicio del cliente">
  <img src="docs/screenshots/03-reservar-cita.png" width="190" alt="Reservar una cita">
  <img src="docs/screenshots/04-mis-citas.png" width="190" alt="Mis citas">
  <img src="docs/screenshots/05-citas-barbero.png" width="190" alt="Citas del barbero">
</p>

<sub>Capturas de la versión web (React Native Web) con los datos de ejemplo de `db/seed.sql`.</sub>

## Funcionalidades

**Cliente**
- Registro, inicio de sesión y recuperación de contraseña con un código enviado por correo.
- Barberías con sus servicios, precios y barberos.
- Reserva de citas: barbero, uno o varios servicios, fecha, hora y notas.
- Lista de citas con su estado, y cancelación.
- Pago de la cita con **Libélula** (pasarela boliviana): enlace o QR de pago y factura electrónica.
- **Forma del rostro** y **simulación de cortes con IA** (Gemini): a partir de una foto propia y un estilo, genera una imagen con el corte aplicado.
- Perfil con foto.

**Barbero**
- Panel con sus citas filtradas por estado (pendiente, aceptada, rechazada, completada, cancelada).
- Aceptar, rechazar o completar citas, y confirmar pagos en efectivo.

## Tecnologías

| Parte | Tecnologías |
|---|---|
| App móvil | React Native 0.78, TypeScript, React Navigation, Vision Camera, AsyncStorage |
| Versión web | Expo + React Native Web |
| Backend | Node.js, Express 5, JWT, bcrypt, express-rate-limit, multer |
| Base de datos | PostgreSQL |
| Servicios externos | Google Gemini (IA), ImgBB (imágenes), Libélula (pagos), EmailJS (correos) |

## Arquitectura

```
App (React Native / web) ──HTTP + JWT──▶ API REST (Express) ──▶ PostgreSQL
                                               │
                                               ├──▶ Gemini   (simulación de cortes)
                                               ├──▶ ImgBB    (fotos de perfil y simulación)
                                               ├──▶ Libélula (pagos y facturas)
                                               └──▶ EmailJS  (códigos de recuperación)
```

- La app nunca guarda claves de servicios externos: las imágenes se suben por `POST /api/uploads/image` y el backend usa su propia clave.
- Las rutas privadas exigen `Authorization: Bearer <token>`. Un cliente solo ve sus citas y un barbero solo las que atiende (`middleware/ownership.js`).
- El login limita los intentos por IP para frenar ataques de fuerza bruta.

```
├── src/
│   ├── config/api.ts          URL del backend (un solo lugar)
│   ├── services/              authFetch (token) y subida de imágenes
│   └── screens/               24 pantallas (cliente, barbero, simulación, pagos)
├── barbersmart-backend/
│   ├── routes/ controllers/   API REST
│   └── middleware/            autenticación JWT y control de acceso
├── db/
│   ├── schema.sql             esquema completo de la base
│   └── seed.sql               datos de ejemplo
└── web/stubs/                 reemplazos web de módulos solo nativos (cámara, archivos)
```

## Cómo ejecutarlo

Requisitos: Node.js 18+, PostgreSQL 14+ y, para la app nativa, el entorno de React Native para Android ([guía oficial](https://reactnative.dev/docs/set-up-your-environment)).

### 1. Base de datos

```bash
createdb barbersmart
psql -d barbersmart -f db/schema.sql
psql -d barbersmart -f db/seed.sql
```

Cuentas de prueba (contraseña `demo1234`):

| Rol | Correo |
|---|---|
| Cliente | `cliente@barbersmart.test` |
| Barbero | `carlos@barbersmart.test` |

### 2. Backend

```bash
cd barbersmart-backend
cp .env.example .env      # completa la conexión a la base y JWT_SECRET
npm install
npm start                 # http://localhost:3001
```

Las claves de Gemini, ImgBB, Libélula y EmailJS son opcionales: sin ellas funcionan el registro, las barberías y las citas, pero no la simulación con IA, la subida de fotos, los pagos ni la recuperación de contraseña.

### 3. App

```bash
npm install
npm run web        # versión web en el navegador
npm run android    # en un emulador o celular Android
```

La app busca el backend en `http://localhost:3001/api`; en el emulador de Android usa `10.0.2.2`. Para un celular físico, define `EXPO_PUBLIC_API_URL` con la IP de tu PC, por ejemplo `http://192.168.1.50:3001/api`.

## Estado del proyecto

- La **detección automática de la forma del rostro** dependía de un servicio en Python que no forma parte del repositorio. Por ahora `POST /api/face-shape/detect` responde 501 y la forma se elige manualmente.
- La simulación usa un modelo experimental de Gemini (`gemini-2.0-flash-exp-image-generation`) que hay que actualizar a uno vigente.
- La versión web sirve para probar y mostrar la app: la cámara y el guardado en la galería solo funcionan en Android e iOS.

## Equipo

Proyecto académico de la carrera de Ingeniería de Sistemas, desarrollado en equipo en 2025:

- **Ferchox**: backend, pagos con Libélula, recuperación de contraseña, seguridad y despliegue.
- **Jhonatan Freddy Soto Ortiz** ([FreddySoto123](https://github.com/FreddySoto123)): estructura inicial de la app, inicio de sesión y registro, perfil, reserva y horario de citas.
- **jdanigh03**: repositorio inicial del proyecto.

## Licencia

[MIT](LICENSE)
