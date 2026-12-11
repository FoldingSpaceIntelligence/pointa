import { describe, expect, test } from 'bun:test';
import {
  ProtocolError,
  createJoinMessage,
  createRegisterMessage,
  createSignalMessage,
  normalizeRoomId,
  parseAnnotationMessage,
  parseServerMessage
} from '../../entry/src/main/ets/protocol/messages';

describe('signaling messages', () => {
  test('creates a register request', () => {
    expect(createRegisterMessage()).toEqual({ type: 'register' });
  });

  test('normalizes exactly six digits', () => {
    expect(normalizeRoomId(' 482913 ')).toBe('482913');
    expect(normalizeRoomId('48291')).toBeNull();
    expect(normalizeRoomId('4829130')).toBeNull();
    expect(normalizeRoomId('48a913')).toBeNull();
  });

  test('creates a valid join request', () => {
    expect(createJoinMessage('482913')).toEqual({ type: 'join', id: '482913' });
    expect(() => createJoinMessage('not-a-room')).toThrow(ProtocolError);
  });

  test('creates a signal wrapper without changing SDP', () => {
    const data = { kind: 'offer', sdp: 'v=0\r\n' };
    expect(createSignalMessage(data)).toEqual({ type: 'signal', data });
  });

  test('parses registered and paired messages', () => {
    expect(parseServerMessage(JSON.stringify({
      type: 'registered',
      id: '482913',
      expiresIn: 600000,
      protocol: 1
    }))).toMatchObject({ type: 'registered', id: '482913' });

    expect(parseServerMessage(JSON.stringify({
      type: 'paired',
      role: 'teacher',
      id: '482913'
    }))).toEqual({ type: 'paired', role: 'teacher', id: '482913' });
  });

  test('rejects malformed or unknown server messages', () => {
    expect(() => parseServerMessage('{')).toThrow(ProtocolError);
    expect(() => parseServerMessage(JSON.stringify({ type: 'registered', id: '123' })))
      .toThrow(ProtocolError);
    expect(() => parseServerMessage(JSON.stringify({ type: 'mystery' })))
      .toThrow(ProtocolError);
  });
});

describe('annotation messages', () => {
  test('accepts normalized point coordinates and clamps TTL', () => {
    expect(parseAnnotationMessage(JSON.stringify({
      type: 'point',
      id: 'p-1',
      x: 0.51,
      y: 0.32,
      ttl: 9000
    }))).toEqual({
      type: 'point',
      id: 'p-1',
      x: 0.51,
      y: 0.32,
      ttl: 3000
    });
  });

  test('accepts normalized strokes and clamps width and TTL', () => {
    expect(parseAnnotationMessage(JSON.stringify({
      type: 'stroke',
      id: 's-1',
      points: [[0.1, 0.2], [0.3, 0.4]],
      width: 100,
      ttl: 5000
    }))).toEqual({
      type: 'stroke',
      id: 's-1',
      points: [[0.1, 0.2], [0.3, 0.4]],
      width: 64,
      ttl: 3000
    });
  });

  test('rejects out-of-range and malformed annotations', () => {
    expect(parseAnnotationMessage(JSON.stringify({
      type: 'point',
      id: 'p-1',
      x: 1.1,
      y: 0.2,
      ttl: 3000
    }))).toBeNull();
    expect(parseAnnotationMessage(JSON.stringify({
      type: 'stroke',
      id: 's-1',
      points: [[0.1, 0.2], [0.3]],
      width: 7,
      ttl: 3000
    }))).toBeNull();
    expect(parseAnnotationMessage('{')).toBeNull();
  });
});
