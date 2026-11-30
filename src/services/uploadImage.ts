import {Platform} from 'react-native';
import {API_URL} from '../config/api';

import {authFetch} from './authFetch';
/**
 * Sube una imagen local (archivo de la cámara o la galería) a través del
 * backend y devuelve su URL pública. La clave de ImgBB vive solo en el
 * servidor, nunca en la app.
 */
export async function uploadImage(
  localUri: string,
  fileName: string,
  mimeType = 'image/jpeg',
): Promise<string> {
  const formData = new FormData();

  if (Platform.OS === 'web') {
    // En la web el selector entrega un blob: o data: URL; lo convertimos a Blob.
    const blob = await (await fetch(localUri)).blob();
    // Los tipos de FormData de React Native no incluyen el 3er argumento del navegador
    (formData as any).append('image', blob, fileName);
  } else {
    formData.append('image', {
      uri:
        Platform.OS === 'android' || localUri.startsWith('file://')
          ? localUri
          : `file://${localUri}`,
      name: fileName,
      type: mimeType,
    } as any);
  }

  const response = await authFetch(`${API_URL}/uploads/image`, {
    method: 'POST',
    body: formData,
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok || !data.url) {
    throw new Error(data.error || 'No se pudo subir la imagen.');
  }
  return data.url as string;
}

/** Tipo MIME a partir de la extensión del archivo. */
export function mimeTypeFromUri(uri: string): string {
  const ext = (uri.split('.').pop() || '').toLowerCase();
  if (ext === 'png') return 'image/png';
  if (ext === 'webp') return 'image/webp';
  if (ext === 'gif') return 'image/gif';
  return 'image/jpeg';
}
