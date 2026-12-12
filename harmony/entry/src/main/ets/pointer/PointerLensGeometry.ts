export interface NormalizedPoint {
  x: number;
  y: number;
}

export interface NormalizedRect {
  x: number;
  y: number;
  width: number;
  height: number;
}

export interface LensFrame {
  x: number;
  y: number;
  width: number;
  height: number;
}

function clamp(value: number, minimum: number, maximum: number): number {
  return Math.min(Math.max(value, minimum), maximum);
}

export function focusedRegion(
  target: NormalizedPoint,
  zoom: number,
  sourceAspect: number,
  viewportAspect: number
): NormalizedRect {
  const safeZoom = Math.max(1, zoom);
  const safeSourceAspect = Math.max(0.01, sourceAspect);
  const safeViewportAspect = Math.max(0.01, viewportAspect);

  let width = Math.min(1, 1 / safeZoom);
  let height = width * safeSourceAspect / safeViewportAspect;
  if (height > 1) {
    height = 1;
    width = Math.min(1, height * safeViewportAspect / safeSourceAspect);
  }

  return {
    x: clamp(target.x - width / 2, 0, 1 - width),
    y: clamp(target.y - height / 2, 0, 1 - height),
    width,
    height
  };
}

export function lensPoint(
  point: NormalizedPoint,
  region: NormalizedRect
): NormalizedPoint {
  if (region.width <= 0 || region.height <= 0) {
    return { x: 0, y: 0 };
  }
  return {
    x: clamp((point.x - region.x) / region.width, 0, 1),
    y: clamp((point.y - region.y) / region.height, 0, 1)
  };
}

export function clampLensFrame(frame: LensFrame, container: LensFrame): LensFrame {
  const width = Math.min(Math.max(frame.width, 1), container.width);
  const height = Math.min(Math.max(frame.height, 1), container.height);
  return {
    x: clamp(frame.x, container.x, container.x + container.width - width),
    y: clamp(frame.y, container.y, container.y + container.height - height),
    width,
    height
  };
}
