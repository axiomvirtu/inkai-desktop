import { Hono } from 'hono'
import type { Bindings } from './index'
import {
  generateSalt,
  generateToken,
  hashPassword,
  verifyPassword,
  sessionExpiry,
  roleToApi,
  requireAuth,
  requireAdmin,
  requireUserManager,
  publicUser,
  portalKeyValid,
  getUserFromToken,
  deleteFirebaseUser,
} from './auth'
import {
  normalizeRole,
  roleToLabel,
  creatableRoles,
  canCreateRole,
  canManageTargetUser,
  applyDojoScope,
  generateTempPassword,
  suggestEmail,
} from './permissions'

type App = Hono<{ Bindings: Bindings; Variables: { user: import('./auth').AuthUser } }>

export function registerAuthRoutes(app: App) {
  app.post('/api/auth/login', async (c) => {
    try {
      const body = await c.req.json<{ email?: string; password?: string; role?: string }>()
      const email = (body.email || '').trim().toLowerCase()
      const password = body.password || ''
      if (!email || !password) {
        return c.json({ success: false, message: 'Email dan kata sandi wajib diisi' }, 400)
      }

      const user = await c.env.DB.prepare(
        'SELECT * FROM users WHERE email = ? AND is_active = 1',
      ).bind(email).first<Record<string, unknown>>()

      if (!user) {
        return c.json({ success: false, message: 'Email atau kata sandi salah' }, 401)
      }

      const ok = await verifyPassword(
        password,
        String(user.password_salt),
        String(user.password_hash),
      )
      if (!ok) {
        return c.json({ success: false, message: 'Email atau kata sandi salah' }, 401)
      }

      if (body.role) {
        const expected = roleToApi(body.role)
        const actual = normalizeRole(String(user.role))
        if (actual !== normalizeRole(expected)) {
          return c.json({
            success: false,
            message: `Akun ini bukan role ${body.role}. Pilih role yang sesuai.`,
          }, 403)
        }
      }

      const token = generateToken()
      await c.env.DB.prepare(
        'INSERT INTO auth_sessions (token, user_id, expires_at) VALUES (?, ?, ?)',
      ).bind(token, user.id, sessionExpiry()).run()

      await c.env.DB.prepare(
        `UPDATE users SET last_login_at = datetime('now') WHERE id = ?`,
      ).bind(user.id).run()

      return c.json({
        success: true,
        token,
        user: publicUser(user),
      })
    } catch (error) {
      return c.json({ success: false, message: (error as Error).message }, 500)
    }
  })

  app.post('/api/auth/logout', async (c) => {
    const header = c.req.header('Authorization')
    if (header?.startsWith('Bearer ')) {
      await c.env.DB.prepare('DELETE FROM auth_sessions WHERE token = ?')
        .bind(header.slice(7)).run()
    }
    return c.json({ success: true })
  })

  /** Registrasi mandiri — akun dibuat dengan status pending (is_active = 0) */
  app.post('/api/auth/register', async (c) => {
    try {
      const body = await c.req.json<{
        email?: string
        password?: string
        name?: string
        phone?: string
        primary_role?: string
        secondary_roles?: string[]
        dojo?: string
        children_count?: number
        children?: Array<{ name: string; nisp?: string; belt?: string; dojo?: string; avatar_url?: string }>
        avatar_url?: string
      }>()

      const email = (body.email || '').trim().toLowerCase()
      const password = body.password || ''
      const name = (body.name || '').trim()

      if (!email || !name || password.length < 6) {
        return c.json({ success: false, message: 'Email, nama, dan kata sandi (min. 6 karakter) wajib diisi' }, 400)
      }

      // Cek email duplikat
      const existing = await c.env.DB.prepare('SELECT id FROM users WHERE email = ?').bind(email).first()
      if (existing) {
        return c.json({ success: false, message: 'Email sudah terdaftar. Silakan gunakan email lain.' }, 409)
      }

      const salt = generateSalt()
      const passwordHash = await hashPassword(password, salt)
      const id = crypto.randomUUID()
      const primaryRole = body.primary_role || 'orangtua'

      await c.env.DB.prepare(
        `INSERT INTO users (id, email, password_hash, password_salt, name, role, is_active, phone, dojo, secondary_roles, avatar_url, registered_at)
         VALUES (?, ?, ?, ?, ?, ?, 0, ?, ?, ?, ?, datetime('now'))`,
      ).bind(
        id, email, passwordHash, salt, name,
        primaryRole,
        body.phone || '',
        body.dojo || '',
        JSON.stringify(body.secondary_roles || []),
        body.avatar_url || '',
      ).run()

      // Simpan data anak jika ada
      if (body.children && body.children.length > 0) {
        for (const child of body.children) {
          const childId = crypto.randomUUID()
          await c.env.DB.prepare(
            `INSERT INTO parent_children (id, athlete_id, name, dojo, belt_label, coach, avatar_url, member_status)
             VALUES (?, ?, ?, ?, ?, '', ?, 'Pending')`,
          ).bind(childId, id, child.name, child.dojo || '', child.belt || '', child.avatar_url || '').run()
        }
      }

      // Buat sesi login meskipun pending (agar bisa terima OneSignal notif)
      const token = generateToken()
      await c.env.DB.prepare(
        'INSERT INTO auth_sessions (token, user_id, expires_at) VALUES (?, ?, ?)',
      ).bind(token, id, sessionExpiry()).run()

      const user = await c.env.DB.prepare('SELECT * FROM users WHERE id = ?').bind(id).first<Record<string, unknown>>()

      return c.json({ success: true, token, user: publicUser(user!), message: 'Pendaftaran berhasil. Menunggu persetujuan admin.' }, 201)
    } catch (error) {
      return c.json({ success: false, message: (error as Error).message }, 500)
    }
  })

  app.get('/api/auth/me', async (c) => {
    const header = c.req.header('Authorization')
    if (!header?.startsWith('Bearer ')) {
      return c.json({ success: false, message: 'Unauthorized' }, 401)
    }
    const user = await getUserFromToken(c.env.DB, header.slice(7))
    if (!user) {
      return c.json({ success: false, message: 'Sesi tidak valid' }, 401)
    }
    return c.json({ success: true, user: publicUser(user as unknown as Record<string, unknown>) })
  })

  app.get('/api/auth/registration-status', async (c) => {
    const header = c.req.header('Authorization')
    if (!header?.startsWith('Bearer ')) {
      return c.json({ success: false, message: 'Unauthorized' }, 401)
    }
    const token = header.slice(7)
    const row = await c.env.DB.prepare(
      `SELECT u.id, u.email, u.name, u.role, u.is_active
       FROM auth_sessions s
       JOIN users u ON u.id = s.user_id
       WHERE s.token = ? AND datetime(s.expires_at) > datetime('now')`,
    ).bind(token).first<{ id: string; email: string; name: string; role: string; is_active: number }>()

    if (!row) {
      return c.json({ success: false, message: 'Sesi tidak valid' }, 401)
    }

    return c.json({
      success: true,
      is_active: row.is_active === 1,
      role: row.role,
      name: row.name,
    })
  })

  app.get('/api/auth/setup-status', async (c) => {
    const portalKey = c.req.header('X-Portal-Key') || ''
    if (!portalKeyValid(c, portalKey)) {
      return c.json({ success: false, message: 'Kode portal tidak valid' }, 403)
    }
    const count = await c.env.DB.prepare('SELECT COUNT(*) as n FROM users').first<{ n: number }>()
    return c.json({ success: true, needs_bootstrap: (count?.n ?? 0) === 0 })
  })

  /** Buat admin pertama — butuh kode portal (hanya jika belum ada user) */
  app.post('/api/auth/bootstrap', async (c) => {
    try {
      const portalKey = c.req.header('X-Portal-Key') || ''
      if (!portalKeyValid(c, portalKey)) {
        return c.json({ success: false, message: 'Kode portal tidak valid' }, 403)
      }

      const count = await c.env.DB.prepare('SELECT COUNT(*) as n FROM users').first<{ n: number }>()
      if ((count?.n ?? 0) > 0) {
        return c.json({ success: false, message: 'Bootstrap sudah dilakukan' }, 400)
      }

      const body = await c.req.json<{
        email?: string; password?: string; name?: string
      }>()
      const email = (body.email || '').trim().toLowerCase()
      const password = body.password || ''
      if (!email || password.length < 8) {
        return c.json({ success: false, message: 'Email dan password min. 8 karakter' }, 400)
      }

      const salt = generateSalt()
      const passwordHash = await hashPassword(password, salt)
      const id = crypto.randomUUID()

      await c.env.DB.prepare(
        `INSERT INTO users (id, email, password_hash, password_salt, name, role, is_active)
         VALUES (?, ?, ?, ?, ?, 'admin', 1)`,
      ).bind(id, email, passwordHash, salt, body.name || 'Administrator').run()

      return c.json({ success: true, id, message: 'Akun admin dibuat' }, 201)
    } catch (error) {
      return c.json({ success: false, message: (error as Error).message }, 500)
    }
  })

  /** Register an admin account in local D1 sqlite - secured with portal key */
  app.post('/api/auth/register-admin', async (c) => {
    try {
      const portalKey = c.req.header('X-Portal-Key') || ''
      if (!portalKeyValid(c, portalKey)) {
        return c.json({ success: false, message: 'Kode portal tidak valid' }, 403)
      }

      const body = await c.req.json<{
        id?: string; email?: string; password?: string; name?: string
      }>()
      const email = (body.email || '').trim().toLowerCase()
      const name = (body.name || '').trim()
      const id = body.id || crypto.randomUUID()
      
      const salt = generateSalt()
      const passwordHash = await hashPassword(body.password || 'admin-pass-dummy', salt)

      await c.env.DB.prepare(
        `INSERT INTO users (id, email, password_hash, password_salt, name, role, is_active)
         VALUES (?, ?, ?, ?, ?, 'admin', 1)`,
      ).bind(id, email, passwordHash, salt, name || email).run()

      return c.json({ success: true, id, message: 'Akun admin berhasil didaftarkan di database lokal' }, 201)
    } catch (error) {
      return c.json({ success: false, message: (error as Error).message }, 500)
    }
  })

  app.get('/api/users/creatable-roles', requireUserManager, async (c) => {
    const actor = c.get('user')
    const roles = creatableRoles(actor)
    return c.json({
      success: true,
      data: roles.map((r) => ({ value: r, label: roleToLabel(r) })),
    })
  })

  app.get('/api/users', requireUserManager, async (c) => {
    try {
      const actor = c.get('user')
      const ar = normalizeRole(actor.role)
      let results: Record<string, unknown>[]

      if (ar === 'pengurus_dojo' && actor.dojo_id) {
        const q = await c.env.DB.prepare(
          `SELECT id, email, name, role, dojo_id, dojo_name, is_active, created_at, last_login_at
           FROM users WHERE dojo_id = ? AND role IN ('pelatih', 'orang_tua')
           ORDER BY created_at DESC`,
        ).bind(actor.dojo_id).all()
        results = q.results as Record<string, unknown>[]
      } else if (ar === 'pengurus_kabupaten') {
        const q = await c.env.DB.prepare(
          `SELECT id, email, name, role, dojo_id, dojo_name, is_active, created_at, last_login_at
           FROM users WHERE role != 'admin' ORDER BY created_at DESC`,
        ).all()
        results = q.results as Record<string, unknown>[]
      } else {
        const q = await c.env.DB.prepare(
          'SELECT id, email, name, role, dojo_id, dojo_name, is_active, created_at, last_login_at FROM users ORDER BY created_at DESC',
        ).all()
        results = q.results as Record<string, unknown>[]
      }

      return c.json({
        success: true,
        data: results.map(publicUser),
      })
    } catch (error) {
      return c.json({ success: false, message: (error as Error).message }, 500)
    }
  })

  app.post('/api/users', requireUserManager, async (c) => {
    try {
      const actor = c.get('user')
      let body = await c.req.json<Record<string, unknown>>()
      body = applyDojoScope(actor, body)

      const targetRole = normalizeRole(String(body.role || 'pelatih'))
      if (!canCreateRole(actor, targetRole)) {
        return c.json({ success: false, message: 'Anda tidak boleh membuat akun dengan role ini' }, 403)
      }

      const name = String(body.name || '').trim()
      let email = String(body.email || '').trim().toLowerCase()
      if (!email && name) email = suggestEmail(name, targetRole)

      let password = String(body.password || '')
      let temporaryPassword: string | undefined
      if (body.auto_generate_password || !password) {
        temporaryPassword = generateTempPassword()
        password = temporaryPassword
      }

      if (!email || password.length < 8) {
        return c.json({ success: false, message: 'Nama, email, dan password min. 8 karakter' }, 400)
      }

      const salt = generateSalt()
      const passwordHash = await hashPassword(password, salt)
      const id = body.id ? String(body.id) : crypto.randomUUID()

      await c.env.DB.prepare(
        `INSERT INTO users (id, email, password_hash, password_salt, name, role, dojo_id, dojo_name, is_active)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      ).bind(
        id, email, passwordHash, salt, name || email, targetRole,
        body.dojo_id || null, body.dojo_name || null,
        body.is_active === false ? 0 : 1,
      ).run()

      return c.json({
        success: true,
        id,
        email,
        temporary_password: temporaryPassword,
        message: temporaryPassword
          ? 'Akun dibuat. Sampaikan password sementara ke user.'
          : 'Akun dibuat',
      }, 201)
    } catch (error) {
      const msg = (error as Error).message
      if (msg.includes('UNIQUE')) {
        return c.json({ success: false, message: 'Email sudah terdaftar' }, 409)
      }
      return c.json({ success: false, message: msg }, 500)
    }
  })

  app.put('/api/users/:id', requireUserManager, async (c) => {
    try {
      const actor = c.get('user')
      const id = c.req.param('id')
      const existing = await c.env.DB.prepare('SELECT * FROM users WHERE id = ?').bind(id).first<Record<string, unknown>>()
      if (!existing) return c.json({ success: false, message: 'User tidak ditemukan' }, 404)

      if (!canManageTargetUser(actor, { role: String(existing.role), dojo_id: existing.dojo_id as string | null })) {
        return c.json({ success: false, message: 'Tidak boleh mengubah user ini' }, 403)
      }

      let body = await c.req.json<Record<string, unknown>>()
      body = applyDojoScope(actor, body)

      const newRole = body.role ? normalizeRole(String(body.role)) : normalizeRole(String(existing.role))
      if (!canCreateRole(actor, newRole) && normalizeRole(actor.role) !== 'admin') {
        return c.json({ success: false, message: 'Role tidak diizinkan' }, 403)
      }

      if (body.password && String(body.password).length >= 8) {
        const salt = generateSalt()
        const passwordHash = await hashPassword(String(body.password), salt)
        await c.env.DB.prepare(
          'UPDATE users SET password_hash = ?, password_salt = ? WHERE id = ?',
        ).bind(passwordHash, salt, id).run()
      }

      await c.env.DB.prepare(
        `UPDATE users SET name = ?, role = ?, dojo_id = ?, dojo_name = ?, is_active = ?
         WHERE id = ?`,
      ).bind(
        body.name ?? existing.name, newRole,
        body.dojo_id ?? existing.dojo_id, body.dojo_name ?? existing.dojo_name,
        body.is_active === false ? 0 : 1, id,
      ).run()

      return c.json({ success: true })
    } catch (error) {
      return c.json({ success: false, message: (error as Error).message }, 500)
    }
  })

  app.delete('/api/users/:id', requireUserManager, async (c) => {
    try {
      const actor = c.get('user')
      const id = c.req.param('id')
      if (id === actor.id) {
        return c.json({ success: false, message: 'Tidak bisa hapus akun sendiri' }, 400)
      }

      const existing = await c.env.DB.prepare('SELECT * FROM users WHERE id = ?').bind(id).first<Record<string, unknown>>()
      if (!existing) return c.json({ success: false, message: 'User tidak ditemukan' }, 404)

      if (!canManageTargetUser(actor, { role: String(existing.role), dojo_id: existing.dojo_id as string | null })) {
        return c.json({ success: false, message: 'Tidak boleh menghapus user ini' }, 403)
      }

      if (normalizeRole(String(existing.role)) === 'admin' && normalizeRole(actor.role) !== 'admin') {
        return c.json({ success: false, message: 'Hanya admin yang boleh menghapus admin' }, 403)
      }

      // Try to delete from Firebase if service account is configured
      const projId = c.env.FIREBASE_PROJECT_ID
      const clientEmail = c.env.FIREBASE_CLIENT_EMAIL
      const privKey = c.env.FIREBASE_PRIVATE_KEY
      if (projId && clientEmail && privKey && id) {
        await deleteFirebaseUser(projId, clientEmail, privKey, id)
      }

      await c.env.DB.prepare('DELETE FROM auth_sessions WHERE user_id = ?').bind(id).run()
      await c.env.DB.prepare('DELETE FROM users WHERE id = ?').bind(id).run()
      return c.json({ success: true })
    } catch (error) {
      return c.json({ success: false, message: (error as Error).message }, 500)
    }
  })
}
