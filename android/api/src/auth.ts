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
  const portalKey = c.req.header('X-Portal-Key') || ''
  if (portalKey && portalKeyValid(c, portalKey)) {
    c.set('user', {
      id: 'admin-bootstrap-id',
      email: 'admin@inkai.id',
      name: 'Super Admin Desktop',
      role: 'admin',
      dojo_id: null,
      dojo_name: null,
      is_active: 1
    })
    return next()
  }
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
  const portalKey = c.req.header('X-Portal-Key') || ''
  if (portalKey && portalKeyValid(c, portalKey)) {
    c.set('user', {
      id: 'admin-bootstrap-id',
      email: 'admin@inkai.id',
      name: 'Super Admin Desktop',
      role: 'admin',
      dojo_id: null,
      dojo_name: null,
      is_active: 1
    })
    return next()
  }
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
  const portalKey = c.req.header('X-Portal-Key') || ''
  if (portalKey && portalKeyValid(c, portalKey)) {
    c.set('user', {
      id: 'admin-bootstrap-id',
      email: 'admin@inkai.id',
      name: 'Super Admin Desktop',
      role: 'admin',
      dojo_id: null,
      dojo_name: null,
      is_active: 1
    })
    return next()
  }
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

async function importPrivateKey(pem: string) {
  const pemHeader = "-----BEGIN PRIVATE KEY-----"
  const pemFooter = "-----END PRIVATE KEY-----"
  const pemContents = pem
    .replace(pemHeader, "")
    .replace(pemFooter, "")
    .replace(/\\n/g, "")
    .replace(/\s/g, "")

  const binaryDerString = atob(pemContents)
  const binaryDer = new Uint8Array(binaryDerString.length)
  for (let i = 0; i < binaryDerString.length; i++) {
    binaryDer[i] = binaryDerString.charCodeAt(i)
  }

  return crypto.subtle.importKey(
    "pkcs8",
    binaryDer.buffer,
    {
      name: "RSASSA-PKCS1-v1_5",
      hash: "SHA-256",
    },
    false,
    ["sign"]
  )
}

function base64url(arr: Uint8Array | ArrayBuffer): string {
  const binary = String.fromCharCode(...new Uint8Array(arr))
  return btoa(binary)
    .replace(/=/g, "")
    .replace(/\+/g, "-")
    .replace(/\//g, "_")
}

export async function getGoogleAuthToken(clientEmail: string, privateKey: string): Promise<string> {
  const key = await importPrivateKey(privateKey)
  const header = {
    alg: "RS256",
    typ: "JWT",
  }
  const iat = Math.floor(Date.now() / 1000)
  const exp = iat + 3600
  const payload = {
    iss: clientEmail,
    scope: "https://www.googleapis.com/auth/identitytoolkit",
    aud: "https://oauth2.googleapis.com/token",
    exp: exp,
    iat: iat,
  }

  const textEncoder = new TextEncoder()
  const headerBase64 = base64url(textEncoder.encode(JSON.stringify(header)))
  const payloadBase64 = base64url(textEncoder.encode(JSON.stringify(payload)))
  const stringToSign = `${headerBase64}.${payloadBase64}`

  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    textEncoder.encode(stringToSign)
  )

  const signatureBase64 = base64url(signature)
  const jwt = `${stringToSign}.${signatureBase64}`

  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: {
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  })

  if (!response.ok) {
    const errorText = await response.text()
    throw new Error(`Failed to exchange JWT for token: ${errorText}`)
  }

  const data = await response.json() as { access_token: string }
  return data.access_token
}

export async function deleteFirebaseUser(projectId: string, clientEmail: string, privateKey: string, uid: string): Promise<boolean> {
  try {
    const token = await getGoogleAuthToken(clientEmail, privateKey)
    const url = `https://identitytoolkit.googleapis.com/v1/projects/${projectId}/accounts:batchDelete`
    const response = await fetch(url, {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${token}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        localIds: [uid],
      }),
    })
    if (!response.ok) {
      const text = await response.text()
      console.error(`Firebase batchDelete error response: ${text}`)
      return false
    }
    const data = await response.json() as any
    console.log("Firebase batchDelete success:", data)
    return true
  } catch (e) {
    console.error("Failed to delete user in Firebase Auth:", e)
    return false
  }
}
