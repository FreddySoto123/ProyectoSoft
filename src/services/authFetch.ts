import AsyncStorage from '@react-native-async-storage/async-storage';

/** Clave donde LoginScreen guarda el token JWT. */
export const TOKEN_STORAGE_KEY = '@user_token';

/**
 * fetch con el token de sesión: agrega "Authorization: Bearer <token>"
 * para las rutas privadas del backend (citas, perfil, pagos, subidas).
 */
export async function authFetch(
  url: string,
  init: RequestInit = {},
): Promise<Response> {
  const token = await AsyncStorage.getItem(TOKEN_STORAGE_KEY);
  const headers: Record<string, string> = {
    ...((init.headers as Record<string, string>) || {}),
  };
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }
  return fetch(url, {...init, headers});
}
