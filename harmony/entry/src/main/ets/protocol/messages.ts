export type PairRole = 'learner' | 'teacher';

export interface RegisterMessage {
  type: 'register';
}

export interface JoinMessage {
  type: 'join';
  id: string;
}

export interface SignalMessage {
  type: 'signal';
  data: SignalData;
}

export interface ByeMessage {
  type: 'bye';
}

export interface SignalData {
  kind: string;
  sdp?: string;
  candidate?: object;
}

export type ClientMessage = RegisterMessage | JoinMessage | SignalMessage | ByeMessage;

export interface HelloMessage {
  type: 'hello';
  service: string;
  protocol: number;
}

export interface RegisteredMessage {
  type: 'registered';
  id: string;
  expiresIn: number;
  protocol: number;
}

export interface PairedMessage {
  type: 'paired';
  role: PairRole;
  id: string;
}

export interface ServerSignalMessage {
  type: 'signal';
  data: SignalData;
}

export interface PeerLeftMessage {
  type: 'peer-left';
  reason: string;
}

export interface ExpiredMessage {
  type: 'expired';
  id: string;
}

export interface ErrorMessage {
  type: 'error';
  code: string;
}

export type ServerMessage =
  | HelloMessage
  | RegisteredMessage
  | PairedMessage
  | ServerSignalMessage
  | PeerLeftMessage
  | ExpiredMessage
  | ErrorMessage;

export interface PointAnnotation {
  type: 'point';
  id: string;
  x: number;
  y: number;
  ttl: number;
}

export interface StrokeAnnotation {
  type: 'stroke';
  id: string;
  points: number[][];
  width: number;
  ttl: number;
}

export interface ClearAnnotation {
  type: 'clear';
}

export type AnnotationMessage = PointAnnotation | StrokeAnnotation | ClearAnnotation;

export class ProtocolError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'ProtocolError';
  }
}

function isRecord(value: object | null): boolean {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function isRoomId(value: string): boolean {
  return /^\d{6}$/.test(value);
}

function isUnit(value: number): boolean {
  return Number.isFinite(value) && value >= 0 && value <= 1;
}

export function normalizeRoomId(value: string): string | null {
  const normalized = value.trim();
  return isRoomId(normalized) ? normalized : null;
}

export function createRegisterMessage(): RegisterMessage {
  return { type: 'register' };
}

export function createJoinMessage(roomId: string): JoinMessage {
  const id = normalizeRoomId(roomId);
  if (id === null) {
    throw new ProtocolError('room id must contain six digits');
  }
  return { type: 'join', id };
}

export function createSignalMessage(data: SignalData): SignalMessage {
  if (!data || typeof data.kind !== 'string' || data.kind.length === 0) {
    throw new ProtocolError('signal data requires a kind');
  }
  return { type: 'signal', data };
}

export function createByeMessage(): ByeMessage {
  return { type: 'bye' };
}

export function parseServerMessage(raw: string): ServerMessage {
  let parsed: object | null = null;
  try {
    parsed = JSON.parse(raw) as object;
  } catch (_) {
    throw new ProtocolError('server message is not valid JSON');
  }
  if (!isRecord(parsed)) {
    throw new ProtocolError('server message must be an object');
  }

  const value = parsed as Record<string, object>;
  const type = value.type;
  if (typeof type !== 'string') {
    throw new ProtocolError('server message is missing type');
  }

  if (type === 'registered') {
    const id = value.id;
    const expiresIn = value.expiresIn;
    if (typeof id !== 'string' || !isRoomId(id) || typeof expiresIn !== 'number') {
      throw new ProtocolError('invalid registered message');
    }
    return parsed as RegisteredMessage;
  }

  if (type === 'paired') {
    const role = value.role;
    const id = value.id;
    if ((role !== 'learner' && role !== 'teacher') || typeof id !== 'string' || !isRoomId(id)) {
      throw new ProtocolError('invalid paired message');
    }
    return parsed as PairedMessage;
  }

  if (type === 'signal') {
    const data = value.data;
    if (!isRecord(data as object) || typeof (data as Record<string, object>).kind !== 'string') {
      throw new ProtocolError('invalid signal message');
    }
    return parsed as ServerSignalMessage;
  }

  if (type === 'hello' || type === 'peer-left' || type === 'expired' || type === 'error') {
    return parsed as ServerMessage;
  }

  throw new ProtocolError(`unknown server message type: ${type}`);
}

export function parseAnnotationMessage(raw: string): AnnotationMessage | null {
  let parsed: object | null = null;
  try {
    parsed = JSON.parse(raw) as object;
  } catch (_) {
    return null;
  }
  if (!isRecord(parsed)) {
    return null;
  }

  const value = parsed as Record<string, object>;
  const type = value.type;
  if (type === 'clear') {
    return { type: 'clear' };
  }

  if (type === 'point') {
    const id = value.id;
    const x = value.x;
    const y = value.y;
    const ttl = value.ttl;
    if (
      typeof id === 'string' &&
      typeof x === 'number' &&
      typeof y === 'number' &&
      typeof ttl === 'number' &&
      isUnit(x) &&
      isUnit(y) &&
      ttl > 0
    ) {
      return { type: 'point', id, x, y, ttl: Math.min(ttl, 3000) };
    }
    return null;
  }

  if (type === 'stroke') {
    const id = value.id;
    const points = value.points;
    const width = value.width;
    const ttl = value.ttl;
    if (
      typeof id !== 'string' ||
      !Array.isArray(points) ||
      points.length === 0 ||
      typeof width !== 'number' ||
      width <= 0 ||
      typeof ttl !== 'number' ||
      ttl <= 0
    ) {
      return null;
    }
    const normalized: number[][] = [];
    for (const point of points) {
      if (
        !Array.isArray(point) ||
        point.length !== 2 ||
        typeof point[0] !== 'number' ||
        typeof point[1] !== 'number' ||
        !isUnit(point[0]) ||
        !isUnit(point[1])
      ) {
        return null;
      }
      normalized.push([point[0], point[1]]);
    }
    return {
      type: 'stroke',
      id,
      points: normalized,
      width: Math.min(width, 64),
      ttl: Math.min(ttl, 3000)
    };
  }

  return null;
}
