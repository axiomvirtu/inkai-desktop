import { Hono } from 'hono'
import type { Bindings } from './index'

type App = Hono<{ Bindings: Bindings }>

const jsonErr = (c: any, error: unknown, code = 500) =>
  c.json({ success: false, message: (error as Error).message }, code)

/** CRUD generik untuk tabel tunggal */
export function registerCrud(
  app: App,
  path: string,
  table: string,
  buildInsert: (body: Record<string, unknown>, id: string) => { sql: string; values: unknown[] },
  buildUpdate?: (body: Record<string, unknown>) => { sets: string; values: unknown[] },
) {
  app.get(path, async (c) => {
    try {
      const { results } = await c.env.DB.prepare(
        `SELECT * FROM ${table} ORDER BY created_at DESC`,
      ).all()
      return c.json({ success: true, data: results })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.get(`${path}/:id`, async (c) => {
    try {
      const row = await c.env.DB.prepare(`SELECT * FROM ${table} WHERE id = ?`)
        .bind(c.req.param('id'))
        .first()
      if (!row) return c.json({ success: false, message: 'Not found' }, 404)
      return c.json({ success: true, data: row })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.post(path, async (c) => {
    try {
      const body = await c.req.json()
      const id = (body.id as string) || crypto.randomUUID()
      const { sql, values } = buildInsert(body, id)
      await c.env.DB.prepare(sql).bind(...values).run()
      return c.json({ success: true, id, message: 'Created' }, 201)
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  if (buildUpdate) {
    app.put(`${path}/:id`, async (c) => {
      try {
        const body = await c.req.json()
        const { sets, values } = buildUpdate(body)
        await c.env.DB.prepare(`UPDATE ${table} SET ${sets} WHERE id = ?`)
          .bind(...values, c.req.param('id'))
          .run()
        return c.json({ success: true, message: 'Updated' })
      } catch (error) {
        return jsonErr(c, error)
      }
    })
  }

  app.delete(`${path}/:id`, async (c) => {
    try {
      await c.env.DB.prepare(`DELETE FROM ${table} WHERE id = ?`)
        .bind(c.req.param('id'))
        .run()
      return c.json({ success: true, message: 'Deleted' })
    } catch (error) {
      return jsonErr(c, error)
    }
  })
}

export function registerChampionshipRoutes(app: App) {
  app.get('/api/championships', async (c) => {
    try {
      const { results: events } = await c.env.DB.prepare(
        'SELECT * FROM championship_events ORDER BY created_at DESC',
      ).all()
      const { results: regs } = await c.env.DB.prepare(
        'SELECT * FROM championship_registrations',
      ).all()
      const { results: res } = await c.env.DB.prepare(
        'SELECT * FROM championship_results',
      ).all()
      const data = (events as Record<string, unknown>[]).map((ev) => ({
        ...ev,
        registrations: (regs as Record<string, unknown>[]).filter((r) => r.event_id === ev.id),
        results: (res as Record<string, unknown>[]).filter((r) => r.event_id === ev.id),
      }))
      return c.json({ success: true, data })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.post('/api/championships', async (c) => {
    try {
      const body = await c.req.json()
      const id = body.id || crypto.randomUUID()
      await c.env.DB.prepare(
        `INSERT INTO championship_events (id, name, venue, tanggal_mulai, tanggal_selesai, status,
          registration_deadline, biaya_pendaftaran, kontak_panitia, deskripsi, pendaftaran_dibuka)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      ).bind(
        id, body.name, body.venue || '', body.tanggal_mulai || '', body.tanggal_selesai || '',
        body.status || 'Dijadwalkan', body.registration_deadline || '', body.biaya_pendaftaran || 'Rp 350.000',
        body.kontak_panitia || '', body.deskripsi || '', body.pendaftaran_dibuka ? 1 : 0,
      ).run()
      return c.json({ success: true, id }, 201)
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.put('/api/championships/:id', async (c) => {
    try {
      const body = await c.req.json()
      const id = c.req.param('id')
      await c.env.DB.prepare(
        `UPDATE championship_events SET name=?, venue=?, tanggal_mulai=?, tanggal_selesai=?, status=?,
          registration_deadline=?, biaya_pendaftaran=?, kontak_panitia=?, deskripsi=?, pendaftaran_dibuka=?
         WHERE id=?`,
      ).bind(
        body.name, body.venue, body.tanggal_mulai, body.tanggal_selesai, body.status,
        body.registration_deadline, body.biaya_pendaftaran, body.kontak_panitia, body.deskripsi,
        body.pendaftaran_dibuka ? 1 : 0, id,
      ).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.delete('/api/championships/:id', async (c) => {
    try {
      const id = c.req.param('id')
      await c.env.DB.prepare('DELETE FROM championship_registrations WHERE event_id = ?').bind(id).run()
      await c.env.DB.prepare('DELETE FROM championship_results WHERE event_id = ?').bind(id).run()
      await c.env.DB.prepare('DELETE FROM championship_events WHERE id = ?').bind(id).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.post('/api/championships/:eventId/registrations', async (c) => {
    try {
      const body = await c.req.json()
      const id = body.id || crypto.randomUUID()
      await c.env.DB.prepare(
        `INSERT INTO championship_registrations (id, event_id, athlete_id, athlete_name, dojo, kategori, kelas, status, tanggal_daftar)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      ).bind(
        id, c.req.param('eventId'), body.athlete_id || '', body.athlete_name, body.dojo || '',
        body.kategori || '', body.kelas || '', body.status || 'Menunggu Pembayaran', body.tanggal_daftar || '',
      ).run()
      return c.json({ success: true, id }, 201)
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.put('/api/championships/:eventId/registrations/:regId', async (c) => {
    try {
      const body = await c.req.json()
      await c.env.DB.prepare(
        `UPDATE championship_registrations SET athlete_id=?, athlete_name=?, dojo=?, kategori=?, kelas=?, status=?, tanggal_daftar=?
         WHERE id=? AND event_id=?`,
      ).bind(
        body.athlete_id, body.athlete_name, body.dojo, body.kategori, body.kelas, body.status, body.tanggal_daftar,
        c.req.param('regId'), c.req.param('eventId'),
      ).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.delete('/api/championships/:eventId/registrations/:regId', async (c) => {
    try {
      await c.env.DB.prepare('DELETE FROM championship_registrations WHERE id = ? AND event_id = ?')
        .bind(c.req.param('regId'), c.req.param('eventId')).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.post('/api/championships/:eventId/results', async (c) => {
    try {
      const body = await c.req.json()
      const id = body.id || crypto.randomUUID()
      await c.env.DB.prepare(
        `INSERT INTO championship_results (id, event_id, athlete_id, athlete_name, dojo, kategori, kelas, peringkat, medali)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      ).bind(
        id, c.req.param('eventId'), body.athlete_id || '', body.athlete_name, body.dojo || '',
        body.kategori || '', body.kelas || '', body.peringkat || '', body.medali || '',
      ).run()
      return c.json({ success: true, id }, 201)
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.delete('/api/championships/:eventId/results/:resultId', async (c) => {
    try {
      await c.env.DB.prepare('DELETE FROM championship_results WHERE id = ? AND event_id = ?')
        .bind(c.req.param('resultId'), c.req.param('eventId')).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })
}

export function registerBeltExamRoutes(app: App) {
  app.get('/api/belt-exams', async (c) => {
    try {
      const { results: sessions } = await c.env.DB.prepare(
        'SELECT * FROM belt_exam_sessions ORDER BY created_at DESC',
      ).all()
      const { results: parts } = await c.env.DB.prepare(
        'SELECT * FROM belt_exam_participants',
      ).all()
      const data = (sessions as Record<string, unknown>[]).map((s) => ({
        ...s,
        participants: (parts as Record<string, unknown>[]).filter((p) => p.session_id === s.id),
      }))
      return c.json({ success: true, data })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.post('/api/belt-exams', async (c) => {
    try {
      const body = await c.req.json()
      const id = body.id || crypto.randomUUID()
      await c.env.DB.prepare(
        `INSERT INTO belt_exam_sessions (id, title, dojo, tanggal, waktu, pelatih, status, biaya_ujian, jatuh_tempo_pembayaran)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      ).bind(
        id, body.title, body.dojo || '', body.tanggal || '', body.waktu || '', body.pelatih || '',
        body.status || 'Dijadwalkan', body.biaya_ujian || 'Rp 250.000', body.jatuh_tempo_pembayaran || '',
      ).run()
      return c.json({ success: true, id }, 201)
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.put('/api/belt-exams/:id', async (c) => {
    try {
      const body = await c.req.json()
      await c.env.DB.prepare(
        `UPDATE belt_exam_sessions SET title=?, dojo=?, tanggal=?, waktu=?, pelatih=?, status=?, biaya_ujian=?, jatuh_tempo_pembayaran=?
         WHERE id=?`,
      ).bind(
        body.title, body.dojo, body.tanggal, body.waktu, body.pelatih, body.status,
        body.biaya_ujian, body.jatuh_tempo_pembayaran, c.req.param('id'),
      ).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.delete('/api/belt-exams/:id', async (c) => {
    try {
      const id = c.req.param('id')
      await c.env.DB.prepare('DELETE FROM belt_exam_participants WHERE session_id = ?').bind(id).run()
      await c.env.DB.prepare('DELETE FROM belt_exam_sessions WHERE id = ?').bind(id).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.post('/api/belt-exams/:sessionId/participants', async (c) => {
    try {
      const body = await c.req.json()
      const id = body.id || crypto.randomUUID()
      await c.env.DB.prepare(
        `INSERT INTO belt_exam_participants (id, session_id, athlete_id, athlete_name, dojo, sabuk_awal, sabuk_target,
          sabuk_awal_color, sabuk_target_color, result, kenaikan2_tingkat, nilai_teknik, catatan)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      ).bind(
        id, c.req.param('sessionId'), body.athlete_id || '', body.athlete_name, body.dojo || '',
        body.sabuk_awal || '', body.sabuk_target || '', body.sabuk_awal_color || 0, body.sabuk_target_color || 0,
        body.result || 'menunggu', body.kenaikan2_tingkat ? 1 : 0, body.nilai_teknik || '', body.catatan || '',
      ).run()
      return c.json({ success: true, id }, 201)
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.put('/api/belt-exams/:sessionId/participants/:partId', async (c) => {
    try {
      const body = await c.req.json()
      await c.env.DB.prepare(
        `UPDATE belt_exam_participants SET athlete_id=?, athlete_name=?, dojo=?, sabuk_awal=?, sabuk_target=?,
          sabuk_awal_color=?, sabuk_target_color=?, result=?, kenaikan2_tingkat=?, nilai_teknik=?, catatan=?
         WHERE id=? AND session_id=?`,
      ).bind(
        body.athlete_id, body.athlete_name, body.dojo, body.sabuk_awal, body.sabuk_target,
        body.sabuk_awal_color, body.sabuk_target_color, body.result, body.kenaikan2_tingkat ? 1 : 0,
        body.nilai_teknik, body.catatan, c.req.param('partId'), c.req.param('sessionId'),
      ).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.delete('/api/belt-exams/:sessionId/participants/:partId', async (c) => {
    try {
      await c.env.DB.prepare('DELETE FROM belt_exam_participants WHERE id = ? AND session_id = ?')
        .bind(c.req.param('partId'), c.req.param('sessionId')).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })
}

export function registerPaymentRoutes(app: App) {
  registerCrud(
    app,
    '/api/payments/bills',
    'payment_bills',
    (body, id) => ({
      sql: `INSERT INTO payment_bills (id, bill_type, title, subtitle, amount_label, amount_rupiah, due_date_label,
        due_date, status, source_id, source_label, athlete_id, athlete_name, dojo, plan_id, billing_period_key)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      values: [
        id, body.bill_type, body.title, body.subtitle || '', body.amount_label || '', body.amount_rupiah || 0,
        body.due_date_label || '', body.due_date || '', body.status || 'belumBayar', body.source_id || '',
        body.source_label || '', body.athlete_id || '', body.athlete_name || '', body.dojo || '',
        body.plan_id || '', body.billing_period_key || '',
      ],
    }),
    (body) => ({
      sets: 'bill_type=?, title=?, subtitle=?, amount_label=?, amount_rupiah=?, due_date_label=?, due_date=?, status=?, source_id=?, source_label=?, athlete_id=?, athlete_name=?, dojo=?, plan_id=?, billing_period_key=?',
      values: [
        body.bill_type, body.title, body.subtitle, body.amount_label, body.amount_rupiah, body.due_date_label,
        body.due_date, body.status, body.source_id, body.source_label, body.athlete_id, body.athlete_name,
        body.dojo, body.plan_id, body.billing_period_key,
      ],
    }),
  )

  app.get('/api/payments/fee-settings', async (c) => {
    try {
      const { results } = await c.env.DB.prepare('SELECT * FROM payment_fee_settings').all()
      return c.json({ success: true, data: results })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.put('/api/payments/fee-settings/:type', async (c) => {
    try {
      const body = await c.req.json()
      await c.env.DB.prepare(
        `INSERT INTO payment_fee_settings (bill_type, amount_label, keterangan, updated_at)
         VALUES (?, ?, ?, datetime('now'))
         ON CONFLICT(bill_type) DO UPDATE SET amount_label=excluded.amount_label, keterangan=excluded.keterangan, updated_at=excluded.updated_at`,
      ).bind(c.req.param('type'), body.amount_label, body.keterangan).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  /** Ganti semua tagihan satu jenis (sync dari ujian/kejuaraan) */
  app.post('/api/payments/bills/sync-by-type', async (c) => {
    try {
      const body = await c.req.json<{ bill_type?: string; bills?: Record<string, unknown>[] }>()
      const billType = body.bill_type
      if (!billType) return c.json({ success: false, message: 'bill_type required' }, 400)

      await c.env.DB.prepare('DELETE FROM payment_bills WHERE bill_type = ?').bind(billType).run()

      const bills = body.bills || []
      for (const b of bills) {
        const id = (b.id as string) || crypto.randomUUID()
        await c.env.DB.prepare(
          `INSERT INTO payment_bills (id, bill_type, title, subtitle, amount_label, amount_rupiah, due_date_label,
            due_date, status, source_id, source_label, athlete_id, athlete_name, dojo, plan_id, billing_period_key)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        ).bind(
          id, billType, b.title, b.subtitle || '', b.amount_label || '', b.amount_rupiah || 0,
          b.due_date_label || '', b.due_date || '', b.status || 'belumBayar', b.source_id || '',
          b.source_label || '', b.athlete_id || '', b.athlete_name || '', b.dojo || '',
          b.plan_id || '', b.billing_period_key || '',
        ).run()
      }
      return c.json({ success: true, count: bills.length })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  app.put('/api/payments/bills/:id/status', async (c) => {
    try {
      const body = await c.req.json<{ status?: string }>()
      await c.env.DB.prepare('UPDATE payment_bills SET status = ? WHERE id = ?')
        .bind(body.status || 'lunas', c.req.param('id')).run()
      return c.json({ success: true })
    } catch (error) {
      return jsonErr(c, error)
    }
  })

  registerCrud(
    app,
    '/api/payments/iuran-plans',
    'iuran_plans',
    (body, id) => ({
      sql: `INSERT INTO iuran_plans (id, dojo_id, dojo_name, name, target_category, frequency, amount_label, keterangan, auto_generate, is_active, due_day_of_month, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'), datetime('now'))`,
      values: [
        id, body.dojo_id, body.dojo_name, body.name, body.target_category || 'Semua Atlet',
        body.frequency || 'bulanan', body.amount_label || '', body.keterangan || '',
        body.auto_generate ? 1 : 0, body.is_active !== false ? 1 : 0, body.due_day_of_month || 10,
      ],
    }),
    (body) => ({
      sets: 'dojo_id=?, dojo_name=?, name=?, target_category=?, frequency=?, amount_label=?, keterangan=?, auto_generate=?, is_active=?, due_day_of_month=?, updated_at=datetime(\'now\')',
      values: [
        body.dojo_id, body.dojo_name, body.name, body.target_category, body.frequency, body.amount_label,
        body.keterangan, body.auto_generate ? 1 : 0, body.is_active ? 1 : 0, body.due_day_of_month,
      ],
    }),
  )
}
