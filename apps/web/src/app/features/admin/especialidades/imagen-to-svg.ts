import ImageTracer from 'imagetracerjs';

/**
 * Convierte una imagen raster (JPG/PNG/WebP) a SVG vectorizado.
 * Si el archivo ya es SVG, lo devuelve tal cual.
 */
export async function convertirASvg(file: File): Promise<File> {
  if (file.type === 'image/svg+xml' || file.name.toLowerCase().endsWith('.svg')) {
    return file;
  }

  const img = await cargarImagen(file);
  const { data, width, height } = dibujarEnCanvas(img);

  const svg = ImageTracer.imagedataToSVG({ width, height, data }, {
    numberofcolors: 16,
    ltres: 1,
    qtres: 1,
    pathomit: 8,
    rightangleenhance: true,
  });

  const nombre = file.name.replace(/\.[^.]+$/, '') + '.svg';
  return new File([svg], nombre, { type: 'image/svg+xml' });
}

function cargarImagen(file: File): Promise<HTMLImageElement> {
  return new Promise((resolve, reject) => {
    const url = URL.createObjectURL(file);
    const img = new Image();
    img.onload = () => {
      URL.revokeObjectURL(url);
      resolve(img);
    };
    img.onerror = () => {
      URL.revokeObjectURL(url);
      reject(new Error('No se pudo leer la imagen.'));
    };
    img.src = url;
  });
}

function dibujarEnCanvas(img: HTMLImageElement): { data: Uint8ClampedArray; width: number; height: number } {
  const w = img.naturalWidth;
  const h = img.naturalHeight;
  const canvas = document.createElement('canvas');
  canvas.width = w;
  canvas.height = h;
  const ctx = canvas.getContext('2d')!;
  ctx.drawImage(img, 0, 0);

  return { data: ctx.getImageData(0, 0, w, h).data, width: w, height: h };
}
