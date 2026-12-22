declare module 'imagetracerjs' {
  interface TraceOptions {
    /** Cantidad de colores para la cuantización (color tracing). */
    numberofcolors?: number;
    /** Umbral de error de línea (menor = más detalle). */
    ltres?: number;
    /** Umbral de cuantización. */
    qtres?: number;
    /** Omite caminos menores a este tamaño en px. */
    pathomit?: number;
    /** Endereza ángulos rectos (mejor para logos). */
    rightangleenhance?: boolean;
    [key: string]: unknown;
  }

  interface ImageDataLike {
    width: number;
    height: number;
    data: Uint8ClampedArray | number[];
  }

  const ImageTracer: {
    imagedataToSVG(imgdata: ImageDataLike, options?: TraceOptions): string;
    imageToSVG(url: string, callback: (svg: string) => void, options?: TraceOptions): void;
  };

  export default ImageTracer;
}
