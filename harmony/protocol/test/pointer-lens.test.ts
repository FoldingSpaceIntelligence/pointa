import { describe, expect, test } from 'bun:test';
import {
  clampLensFrame,
  focusedRegion,
  lensPoint
} from '../../entry/src/main/ets/pointer/PointerLensGeometry';

describe('pointer lens geometry', () => {
  test('centers a normal annotation and preserves viewport aspect', () => {
    const region = focusedRegion(
      { x: 0.5, y: 0.5 },
      2,
      0.5,
      0.8
    );

    expect(region.x + region.width / 2).toBeCloseTo(0.5);
    expect(region.y + region.height / 2).toBeCloseTo(0.5);
    expect(region.width).toBeCloseTo(0.5);
    expect((region.width * 0.5) / region.height).toBeCloseTo(0.8);
  });

  test('clamps a top-right annotation inside the source screen', () => {
    const region = focusedRegion(
      { x: 0.96, y: 0.04 },
      2,
      0.5,
      0.8
    );

    expect(region.x).toBeGreaterThanOrEqual(0);
    expect(region.y).toBeGreaterThanOrEqual(0);
    expect(region.x + region.width).toBeLessThanOrEqual(1);
    expect(region.y + region.height).toBeLessThanOrEqual(1);
  });

  test('maps a normalized annotation into lens coordinates', () => {
    const point = lensPoint(
      { x: 0.45, y: 0.2 },
      { x: 0.4, y: 0.1, width: 0.2, height: 0.25 }
    );

    expect(point.x).toBeCloseTo(0.25);
    expect(point.y).toBeCloseTo(0.4);
  });

  test('keeps a dragged lens frame inside its container', () => {
    const frame = clampLensFrame(
      { x: 320, y: 760, width: 190, height: 230 },
      { x: 0, y: 0, width: 390, height: 844 }
    );

    expect(frame.x).toBeGreaterThanOrEqual(0);
    expect(frame.y).toBeGreaterThanOrEqual(0);
    expect(frame.x + frame.width).toBeLessThanOrEqual(390);
    expect(frame.y + frame.height).toBeLessThanOrEqual(844);
  });
});
