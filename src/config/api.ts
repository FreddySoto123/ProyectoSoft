import {Platform} from 'react-native';

/**
 * Dirección del backend de BarberSmart, en un solo lugar.
 *
 * Para apuntar a otro servidor sin tocar el código, define la variable
 * EXPO_PUBLIC_API_URL (por ejemplo, http://192.168.1.50:3001/api con la IP
 * de tu PC cuando pruebas la app en un celular físico).
 */
const DEFAULT_API_URL =
  Platform.OS === 'android'
    ? 'http://10.0.2.2:3001/api' // En el emulador de Android, 10.0.2.2 es la PC
    : 'http://localhost:3001/api';

export const API_URL: string =
  process.env.EXPO_PUBLIC_API_URL || DEFAULT_API_URL;
