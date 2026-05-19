import type { AuthUser } from './auth'

export type UserRole =
  | 'admin'
  | 'pengurus_kabupaten'
  | 'pengurus_dojo'
  | 'pelatih'
  | 'orang_tua'
  | 'pengurus' // legacy

export function normalizeRole(role: string): UserRole {
  if (role === 'pengurus') return 'pengurus_dojo'
  return role as UserRole
}

export function roleToLabel(role: string): string {
  switch (normalizeRole(role)) {
    case 'admin':
      return 'Admin'
    case 'pengurus_kabupaten':
      return 'Pengurus Kabupaten'
    case 'pengurus_dojo':
      return 'Pengurus Dojo'
    case 'pelatih':
      return 'Pelatih'
    case 'orang_tua':
      return 'Orang Tua'
    default:
      return role
  }
}

export function roleToApi(roleLabel: string): string {
  switch (roleLabel) {
    case 'Admin':
      return 'admin'
    case 'Pengurus Kabupaten':
      return 'pengurus_kabupaten'
    case 'Pengurus Dojo':
    case 'Pengurus':
      return 'pengurus_dojo'
    case 'Pelatih':
      return 'pelatih'
    case 'Orang Tua':
      return 'orang_tua'
    default:
      return roleLabel.toLowerCase().replace(/\s+/g, '_')
  }
}

/** Role yang boleh dipilih saat login (harus cocok dengan akun) */
export const LOGIN_ROLE_LABELS = [
  'Admin',
  'Pengurus Kabupaten',
  'Pengurus Dojo',
  'Pelatih',
  'Orang Tua',
] as const

export function canManageUsers(actor: AuthUser): boolean {
  const r = normalizeRole(actor.role)
  return r === 'admin' || r === 'pengurus_kabupaten' || r === 'pengurus_dojo'
}

export function canAccessPayments(actor: AuthUser): boolean {
  const r = normalizeRole(actor.role)
  return r === 'admin' || r === 'pengurus_dojo'
}

export function creatableRoles(actor: AuthUser): UserRole[] {
  const r = normalizeRole(actor.role)
  switch (r) {
    case 'admin':
      return ['admin', 'pengurus_kabupaten', 'pengurus_dojo', 'pelatih', 'orang_tua']
    case 'pengurus_kabupaten':
      return ['pengurus_dojo', 'pelatih', 'orang_tua']
    case 'pengurus_dojo':
      return ['pelatih', 'orang_tua']
    default:
      return []
  }
}

export function canCreateRole(actor: AuthUser, targetRole: string): boolean {
  const target = normalizeRole(targetRole)
  return creatableRoles(actor).includes(target)
}

export function canManageTargetUser(actor: AuthUser, target: { role: string; dojo_id?: string | null }): boolean {
  const actorRole = normalizeRole(actor.role)
  const targetRole = normalizeRole(target.role)

  if (actorRole === 'admin') return true

  if (actorRole === 'pengurus_kabupaten') {
    return ['pengurus_dojo', 'pelatih', 'orang_tua'].includes(targetRole)
  }

  if (actorRole === 'pengurus_dojo') {
    if (!['pelatih', 'orang_tua'].includes(targetRole)) return false
    if (target.dojo_id && actor.dojo_id && target.dojo_id !== actor.dojo_id) return false
    return true
  }

  return false
}

export function applyDojoScope(actor: AuthUser, body: Record<string, unknown>): Record<string, unknown> {
  const r = normalizeRole(actor.role)
  if (r === 'pengurus_dojo' && actor.dojo_id) {
    return {
      ...body,
      dojo_id: actor.dojo_id,
      dojo_name: actor.dojo_name ?? body.dojo_name,
    }
  }
  return body
}

export function generateTempPassword(length = 10): string {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
  const bytes = new Uint8Array(length)
  crypto.getRandomValues(bytes)
  return Array.from(bytes, (b) => chars[b % chars.length]).join('')
}

export function suggestEmail(name: string, role: string): string {
  const slug = name
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/[^a-z0-9]+/g, '.')
    .replace(/^\.+|\.+$/g, '')
    .slice(0, 24) || 'user'
  const rolePart = normalizeRole(role).split('_')[0]
  return `${slug}.${rolePart}@inkai.app`
}
