import { Hono } from 'hono'
import { cors } from 'hono/cors'
import {
  registerCrud,
  registerChampionshipRoutes,
  registerBeltExamRoutes,
  registerPaymentRoutes,
} from './routes'
import { registerAuthRoutes } from './auth-routes'
import { registerPortalRoutes } from './portal'

export type Bindings = {
  DB: D1Database
  BUCKET: R2Bucket
  ADMIN_PORTAL_KEY: string
  JWT_SECRET: string
  ONESIGNAL_APP_ID?: string
  ONESIGNAL_REST_API_KEY?: string
  FIREBASE_PROJECT_ID?: string
  FIREBASE_CLIENT_EMAIL?: string
  FIREBASE_PRIVATE_KEY?: string
}

const app = new Hono<{ Bindings: Bindings }>()

app.use('/*', cors())

app.get('/', (c) => c.json({
  success: true,
  message: 'INKAI API is running!',
  endpoints: [
    '/api/dojos', '/api/athletes', '/api/coaches', '/api/pengurus',
    '/api/championships', '/api/belt-exams', '/api/schedules',
    '/api/payments/bills', '/api/payments/fee-settings', '/api/payments/iuran-plans',
    '/api/parent-children', '/api/auth/login', '/api/users', '/portal',
  ],
}))

registerAuthRoutes(app)
registerPortalRoutes(app)

// ========== R2 STORAGE UPLOADS ==========
app.post('/api/upload', async (c) => {
  try {
    const body = await c.req.parseBody()
    const file = body['file']
    if (!file || !(file instanceof File)) {
      return c.json({ success: false, message: 'No file uploaded' }, 400)
    }

    const key = body['key']
    let filename = ''
    if (key && typeof key === 'string') {
      filename = key
    } else {
      const ext = file.name.split('.').pop() || 'png'
      filename = `upload_${Date.now()}_${Math.random().toString(36).substring(7)}.${ext}`
    }
    
    await c.env.BUCKET.put(filename, await file.arrayBuffer(), {
      httpMetadata: { contentType: file.type || 'application/octet-stream' }
    })

    const url = `${new URL(c.req.url).origin}/api/uploads/${filename}`
    return c.json({ success: true, url })
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

app.get('/api/uploads/:filename', async (c) => {
  const filename = c.req.param('filename')
  const object = await c.env.BUCKET.get(filename)
  if (!object) return c.notFound()

  const headers = new Headers()
  object.writeHttpMetadata(headers)
  headers.set('etag', object.httpEtag)

  return new Response(object.body, { headers })
})

// ========== DOJOS ==========
app.get('/api/dojos', async (c) => {
  try {
    const { results } = await c.env.DB.prepare('SELECT * FROM dojos ORDER BY created_at DESC').all()
    return c.json({ success: true, data: results })
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

app.post('/api/dojos', async (c) => {
  try {
    const body = await c.req.json()
    const id = body.id || crypto.randomUUID()
    await c.env.DB.prepare(
      `INSERT INTO dojos (id, name, branch, address, provinsi, pengurus, status, image_url, summary_json)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    ).bind(
      id, body.name, body.branch || 'Cabang', body.address || '', body.provinsi || 'Jawa Timur',
      body.pengurus || '', body.status || 'Aktif', body.image_url || '', body.summary_json || null,
    ).run()
    return c.json({ success: true, id }, 201)
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

app.put('/api/dojos/:id', async (c) => {
  try {
    const body = await c.req.json()
    await c.env.DB.prepare(
      `UPDATE dojos SET name=?, branch=?, address=?, provinsi=?, pengurus=?, status=?, image_url=?, summary_json=? WHERE id=?`,
    ).bind(
      body.name, body.branch, body.address, body.provinsi, body.pengurus, body.status,
      body.image_url, body.summary_json, c.req.param('id'),
    ).run()
    return c.json({ success: true })
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

app.delete('/api/dojos/:id', async (c) => {
  try {
    await c.env.DB.prepare('DELETE FROM dojos WHERE id = ?').bind(c.req.param('id')).run()
    return c.json({ success: true })
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

// ========== ATHLETES ==========
app.get('/api/athletes', async (c) => {
  try {
    const { results } = await c.env.DB.prepare('SELECT * FROM athletes ORDER BY created_at DESC').all()
    return c.json({ success: true, data: results })
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

app.post('/api/athletes', async (c) => {
  try {
    const body = await c.req.json()
    const id = body.id || crypto.randomUUID()
    await c.env.DB.prepare(
      `INSERT INTO athletes (id, name, nisp, nik, gender, birth_date, category, branch, dojo_id,
        sabuk, sabuk_label, sabuk_color, pelatih, avatar_url, status, profile_json)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    ).bind(
      id, body.name, body.nisp || '', body.nik || '', body.gender || '', body.birth_date || '',
      body.category || '', body.branch || '', body.dojo_id || '', body.sabuk || 'putih',
      body.sabuk_label || 'Putih', body.sabuk_color || 4294967295, body.pelatih || '',
      body.avatar_url || '', body.status || 'Aktif', body.profile_json || null,
    ).run()
    return c.json({ success: true, id }, 201)
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

app.put('/api/athletes/:id', async (c) => {
  try {
    const body = await c.req.json()
    await c.env.DB.prepare(
      `UPDATE athletes SET name=?, nisp=?, nik=?, gender=?, birth_date=?, category=?, branch=?, dojo_id=?,
        sabuk=?, sabuk_label=?, sabuk_color=?, pelatih=?, avatar_url=?, status=?, profile_json=? WHERE id=?`,
    ).bind(
      body.name, body.nisp, body.nik, body.gender, body.birth_date, body.category, body.branch, body.dojo_id,
      body.sabuk, body.sabuk_label, body.sabuk_color, body.pelatih, body.avatar_url, body.status, body.profile_json,
      c.req.param('id'),
    ).run()
    return c.json({ success: true })
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

app.delete('/api/athletes/:id', async (c) => {
  try {
    await c.env.DB.prepare('DELETE FROM athletes WHERE id = ?').bind(c.req.param('id')).run()
    return c.json({ success: true })
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

// ========== COACHES (PELATIH) ==========
registerCrud(
  app,
  '/api/coaches',
  'coaches',
  (body, id) => ({
    sql: `INSERT INTO coaches (id, name, dojo_id, dojo_name, sabuk, sabuk_label, sabuk_color, spesialisasi, tgl_bergabung, status, avatar_url, profile_json)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    values: [
      id, body.name, body.dojo_id || '', body.dojo_name || '', body.sabuk || '', body.sabuk_label || '',
      body.sabuk_color || 0, body.spesialisasi || '', body.tgl_bergabung || '', body.status || 'Aktif',
      body.avatar_url || '', body.profile_json || null,
    ],
  }),
  (body) => ({
    sets: 'name=?, dojo_id=?, dojo_name=?, sabuk=?, sabuk_label=?, sabuk_color=?, spesialisasi=?, tgl_bergabung=?, status=?, avatar_url=?, profile_json=?',
    values: [
      body.name, body.dojo_id, body.dojo_name, body.sabuk, body.sabuk_label, body.sabuk_color,
      body.spesialisasi, body.tgl_bergabung, body.status, body.avatar_url, body.profile_json,
    ],
  }),
)

// ========== PENGURUS ==========
registerCrud(
  app,
  '/api/pengurus',
  'pengurus',
  (body, id) => ({
    sql: `INSERT INTO pengurus (id, name, dojo_id, dojo_name, jabatan, tgl_masuk, status, avatar_url, profile_json)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    values: [
      id, body.name, body.dojo_id || '', body.dojo_name || '', body.jabatan || '', body.tgl_masuk || '',
      body.status || 'Aktif', body.avatar_url || '', body.profile_json || null,
    ],
  }),
  (body) => ({
    sets: 'name=?, dojo_id=?, dojo_name=?, jabatan=?, tgl_masuk=?, status=?, avatar_url=?, profile_json=?',
    values: [
      body.name, body.dojo_id, body.dojo_name, body.jabatan, body.tgl_masuk, body.status, body.avatar_url, body.profile_json,
    ],
  }),
)

// ========== CHAMPIONSHIPS & BELT EXAMS ==========
registerChampionshipRoutes(app)
registerBeltExamRoutes(app)

// ========== SCHEDULES ==========
registerCrud(
  app,
  '/api/schedules',
  'schedule_events',
  (body, id) => ({
    sql: `INSERT INTO schedule_events (id, title, location, time_label, status, event_type, start_datetime, end_datetime, date_key, attendance, icon_color, dojo_id)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    values: [
      id, body.title, body.location || '', body.time_label || '', body.status || 'Mendatang',
      body.event_type || 'latihan', body.start_datetime, body.end_datetime || null, body.date_key || '',
      body.attendance || null, body.icon_color || 0, body.dojo_id || '',
    ],
  }),
  (body) => ({
    sets: 'title=?, location=?, time_label=?, status=?, event_type=?, start_datetime=?, end_datetime=?, date_key=?, attendance=?, icon_color=?, dojo_id=?',
    values: [
      body.title, body.location, body.time_label, body.status, body.event_type, body.start_datetime,
      body.end_datetime, body.date_key, body.attendance, body.icon_color, body.dojo_id,
    ],
  }),
)

// ========== PAYMENTS ==========
registerPaymentRoutes(app)

// ========== PARENT CHILDREN ==========
registerCrud(
  app,
  '/api/parent-children',
  'parent_children',
  (body, id) => ({
    sql: `INSERT INTO parent_children (id, athlete_id, name, dojo, belt_label, belt_color, coach, avatar_url, member_status, stats_json)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    values: [
      id, body.athlete_id || '', body.name, body.dojo || '', body.belt_label || '',
      body.belt_color || 0, body.coach || '', body.avatar_url || '', body.member_status || 'Aktif',
      body.stats_json || null,
    ],
  }),
  (body) => ({
    sets: 'athlete_id=?, name=?, dojo=?, belt_label=?, belt_color=?, coach=?, avatar_url=?, member_status=?, stats_json=?',
    values: [
      body.athlete_id, body.name, body.dojo, body.belt_label, body.belt_color, body.coach,
      body.avatar_url, body.member_status, body.stats_json,
    ],
  }),
)

// ========== ONESIGNAL SECURE NOTIFICATIONS ==========
app.get('/api/notifications', async (c) => {
  try {
    const userDojoId = c.req.query('dojo_id') || ''
    const userRole = c.req.query('role') || ''

    const appId = c.env.ONESIGNAL_APP_ID || '69c788d6-cca7-4f84-91bf-84e275159a1a'
    
    // Proteksi: Jika variabel di Cloudflare rusak / terpotong (misal hanya 25 karakter),
    // sistem akan otomatis fallback ke kunci 112 karakter asli yang valid!
    const rawKey = c.env.ONESIGNAL_REST_API_KEY || ''
    const restApiKey = (rawKey.startsWith('os_v2_app_') && rawKey.length > 50)
      ? rawKey
      : 'os_v2_app_nhdyrvwmu5hyjen7qtrhkfm2djfv3qn6ygseiq5csgnc37bn4ckcunlvslhaagegbjojwdpc2badqeqv6fl45q4nuwtvutdna7nakyy'

    if (!appId || !restApiKey) {
      return c.json({ success: false, message: 'OneSignal is not configured on the server' }, 400)
    }

    const res = await fetch(`https://onesignal.com/api/v1/notifications?app_id=${appId}`, {
      headers: {
        'Authorization': `Key ${restApiKey}`,
        'Content-Type': 'application/json; charset=utf-8'
      }
    })

    if (!res.ok) {
      const err = await res.json() as any
      const errMsg = err.errors?.toString() || 'Failed to fetch from OneSignal';
      return c.json({ 
        success: false, 
        message: `${errMsg} (AppID: ${appId}, KeyPrefix: ${restApiKey.substring(0, 15)}..., Len: ${restApiKey.length})` 
      }, res.status)
    }

    const data = await res.json() as any
    let notifications = data.notifications || []

    // Filter notifications dynamically based on target dojo and user role
    // Admins bypass filtering (can see everything)
    if (userRole !== 'admin') {
      let userRoleLabel = 'Semua'
      if (userRole === 'pengurus_kabupaten') userRoleLabel = 'Pengurus Kabupaten'
      else if (userRole === 'pengurus_dojo') userRoleLabel = 'Pengurus Dojo'
      else if (userRole === 'pelatih') userRoleLabel = 'Pelatih'
      else if (userRole === 'orang_tua') userRoleLabel = 'Orang Tua / Wali'

      notifications = notifications.filter((notif: any) => {
        const targetDojoId = notif.data?.dojo_id || ''
        const targetRoles = notif.data?.target_roles || ['Semua']

        // 1. Role Match
        const roleMatch = targetRoles.includes('Semua') || targetRoles.includes(userRoleLabel)

        // 2. Dojo Match
        // If it's Pengurus Kabupaten, they don't have a specific Dojo, so they can see it if roleMatch is true.
        // For others, if the notification has a specific Dojo, it must match.
        let dojoMatch = true
        if (userRole !== 'pengurus_kabupaten') {
          dojoMatch = targetDojoId === '' || targetDojoId === userDojoId
        }

        return roleMatch && dojoMatch
      })
    }

    return c.json({ success: true, data: notifications })
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

// ========== ONESIGNAL SECURE SEND NOTIFICATION ==========
app.post('/api/notifications', async (c) => {
  try {
    const body = await c.req.json()
    const appId = c.env.ONESIGNAL_APP_ID || '69c788d6-cca7-4f84-91bf-84e275159a1a'
    
    const rawKey = c.env.ONESIGNAL_REST_API_KEY || ''
    const restApiKey = (rawKey.startsWith('os_v2_app_') && rawKey.length > 50)
      ? rawKey
      : 'os_v2_app_nhdyrvwmu5hyjen7qtrhkfm2djfv3qn6ygseiq5csgnc37bn4ckcunlvslhaagegbjojwdpc2badqeqv6fl45q4nuwtvutdna7nakyy'

    if (!appId || !restApiKey) {
      return c.json({ success: false, message: 'OneSignal is not configured on the server' }, 400)
    }

    const title = body.title || 'Info INKAI'
    const message = body.body || body.message || 'Ada informasi baru untuk Anda.'
    const targetDojoId = body.dojo_id || ''
    const targetRoles = body.target_roles || ['Semua']

    const res = await fetch('https://onesignal.com/api/v1/notifications', {
      method: 'POST',
      headers: {
        'Authorization': `Key ${restApiKey}`,
        'Content-Type': 'application/json; charset=utf-8'
      },
      body: JSON.stringify({
        app_id: appId,
        included_segments: ['All'],
        headings: { en: title, id: title },
        contents: { en: message, id: message },
        data: {
          dojo_id: targetDojoId,
          target_roles: targetRoles
        }
      })
    })

    if (!res.ok) {
      const err = await res.json() as any
      const errMsg = err.errors?.toString() || 'Failed to send notification';
      return c.json({ 
        success: false, 
        message: `${errMsg} (AppID: ${appId}, KeyPrefix: ${restApiKey.substring(0, 15)}..., Len: ${restApiKey.length})` 
      }, res.status)
    }

    const data = await res.json() as any
    return c.json({ success: true, id: data.id })
  } catch (error) {
    return c.json({ success: false, message: (error as Error).message }, 500)
  }
})

// ========== SISTEM UPDATE APK MANDIRI ==========
app.get('/api/app-version', (c) => {
  return c.json({
    success: true,
    data: {
      latest_version: '1.0.1', // Naikkan versi di sini saat merilis APK baru
      apk_url: 'https://inkai-api.sneppec97.workers.dev/api/uploads/inkai-latest.apk', // Link download APK dari R2 Storage
      force_update: false, // Set 'true' jika wajib update (aplikasi terkunci sebelum diupdate)
      changelog: [
        'Penyesuaian responsivitas E-KTA untuk versi Web & Desktop.',
        'Sistem notifikasi dan cek pembaruan kini aktif untuk semua platform.',
        'Peningkatan stabilitas dan perbaikan bug minor UI.'
      ]
    }
  })
})

export default app
