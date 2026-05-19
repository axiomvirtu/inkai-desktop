import type { Context } from 'hono'
import type { Bindings } from './index'
import { roleToLabel as roleLabel } from './permissions'

export type AuthUser = {
  id: string
  email: string
  name: string
  role: string
  dojo_id: string | null
  dojo_name: string | null
  is_active: number
}

type AuthEnv = { Bindings: Bindings; Variables: { user: AuthUser } }

const SESSION_DAYS = 30

export function generateSalt(): string {
  const bytes = new Uint8Array(16)
  crypto.getRandomValues(bytes)
  return btoa(String.fromCharCode(...bytes))
}

export async function hashPassword(password: string, salt: string): Promise<string> {
  const enc = new TextEncoder()
  const keyMaterial = await crypto.subtle.importKey(
    'raw',
    enc.encode(password),
    'PBKDF2',
    false,
    ['deriveBits'],
  )
  const bits = await crypto.subtle.deriveBits(
    {
      name: 'PBKDF2',
      salt: enc.encode(salt),
      iterations: 100_000,
      hash: 'SHA-256',
    },
    keyMaterial,
    256,
  )
  return btoa(String.fromCharCode(...new Uint8Array(bits)))
}

export async function verifyPassword(
  password: string,
  salt: string,
  hash: string,
): Promise<boolean> {
  const computed = await hashPassword(password, salt)
  return computed === hash
}

export function generateToken(): string {
  const bytes = new Uint8Array(32)
  crypto.getRandomValues(bytes)
  return Array.from(bytes, (b) => b.toString(16).padStart(2, '0')).join('')
}

export function sessionExpiry(): string {
  const d = new Date()
  d.setDate(d.getDate() + SESSION_DAYS)
  return d.toISOString()
}

export { roleToApi, roleToLabel, normalizeRole } from './permissions'

export async function getUserFromToken(
  db: D1Database,
  token: string,
): Promise<AuthUser | null> {
  const row = await db.prepare(
    `SELECT u.id, u.email, u.name, u.role, u.dojo_id, u.dojo_name, u.is_active
     FROM auth_sessions s
     JOIN users u ON u.id = s.user_id
     WHERE s.token = ? AND datetime(s.expires_at) > datetime('now') AND u.is_active = 1`,
  ).bind(token).first<AuthUser>()
  return row ?? null
}

export async function requireAuth(c: Context<AuthEnv>, next: () => Promise<void>) {
  const header = c.req.header('Authorization')
  if (!header?.startsWith('Bearer ')) {
    return c.json({ success: false, message: 'Unauthorized' }, 401)
  }
  const user = await getUserFromToken(c.env.DB, header.slice(7))
  if (!user) {
    return c.json({ success: false, message: 'Sesi tidak valid atau kedaluwarsa' }, 401)
  }
  c.set('user', user)
  return next()
}

export async function requireAdmin(c: Context<AuthEnv>, next: () => Promise<void>) {
  const header = c.req.header('Authorization')
  if (!header?.startsWith('Bearer ')) {
    return c.json({ success: false, message: 'Unauthorized' }, 401)
  }
  const user = await getUserFromToken(c.env.DB, header.slice(7))
  if (!user) {
    return c.json({ success: false, message: 'Sesi tidak valid atau kedaluwarsa' }, 401)
  }
  if (user.role !== 'admin') {
    return c.json({ success: false, message: 'Hanya admin' }, 403)
  }
  c.set('user', user)
  return next()
}

export async function requireUserManager(c: Context<AuthEnv>, next: () => Promise<void>) {
  const header = c.req.header('Authorization')
  if (!header?.startsWith('Bearer ')) {
    return c.json({ success: false, message: 'Unauthorized' }, 401)
  }
  const user = await getUserFromToken(c.env.DB, header.slice(7))
  if (!user) {
    return c.json({ success: false, message: 'Sesi tidak valid atau kedaluwarsa' }, 401)
  }
  const { canManageUsers } = await import('./permissions')
  if (!canManageUsers(user)) {
    return c.json({ success: false, message: 'Tidak punya akses kelola user' }, 403)
  }
  c.set('user', user)
  return next()
}

export function portalKeyValid(c: Context<{ Bindings: Bindings }>, key: string): boolean {
  const expected = c.env.ADMIN_PORTAL_KEY
  if (!expected || expected.length < 8) return false
  return key === expected
}

export function publicUser(row: Record<string, unknown>) {
  return {
    id: row.id,
    email: row.email,
    name: row.name,
    role: row.role,
    role_label: roleLabel(String(row.role)),
    dojo_id: row.dojo_id,
    dojo_name: row.dojo_name,
    is_active: row.is_active === 1,
    created_at: row.created_at,
    last_login_at: row.last_login_at,
  }
}
