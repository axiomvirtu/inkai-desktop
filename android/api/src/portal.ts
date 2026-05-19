import type { Context } from 'hono'
import type { Bindings } from './index'
import { portalKeyValid } from './auth'

export function registerPortalRoutes(app: {
  get: (path: string, handler: (c: Context<{ Bindings: Bindings }>) => Response | Promise<Response>) => void
  post: (path: string, handler: (c: Context<{ Bindings: Bindings }>) => Response | Promise<Response>) => void
}) {
  app.post('/api/portal/verify', async (c) => {
    const body = await c.req.json<{ key?: string }>().catch(() => ({ key: '' }))
    const key = body.key || c.req.header('X-Portal-Key') || ''
    if (!portalKeyValid(c, key)) {
      return c.json({ success: false, message: 'Kode akses portal salah' }, 403)
    }
    return c.json({ success: true, message: 'Akses portal valid' })
  })

  app.get('/portal', (c) => {
    return c.html(PORTAL_HTML, 200, {
      'Cache-Control': 'no-store',
      'X-Robots-Tag': 'noindex, nofollow',
    })
  })
}

const PORTAL_HTML = `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <meta name="robots" content="noindex, nofollow" />
  <title>INKAI — Portal Admin Privat</title>
  <style>
    * { box-sizing: border-box; }
    body { font-family: system-ui, -apple-system, Segoe UI, sans-serif; margin: 0; min-height: 100vh;
      background: linear-gradient(145deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%); color: #1a1a2e; }
    .wrap { max-width: 960px; margin: 0 auto; padding: 24px 16px 48px; }
    .card { background: #fff; border-radius: 16px; padding: 28px; box-shadow: 0 20px 60px rgba(0,0,0,.25); margin-bottom: 20px; }
    h1 { margin: 0 0 8px; font-size: 1.5rem; color: #c62828; }
    .sub { color: #666; font-size: 0.9rem; margin-bottom: 24px; }
    label { display: block; font-weight: 600; font-size: 0.85rem; margin-bottom: 6px; }
    input, select { width: 100%; padding: 12px; border: 1px solid #ddd; border-radius: 10px; font-size: 1rem; margin-bottom: 16px; }
    button { background: #c62828; color: #fff; border: none; padding: 12px 20px; border-radius: 10px;
      font-weight: 600; cursor: pointer; font-size: 1rem; }
    button:hover { background: #b71c1c; }
    button.secondary { background: #eceff1; color: #37474f; }
    button.danger { background: #d32f2f; }
    .hidden { display: none !important; }
    .err { background: #ffebee; color: #c62828; padding: 12px; border-radius: 8px; margin-bottom: 16px; font-size: 0.9rem; }
    .ok { background: #e8f5e9; color: #2e7d32; padding: 12px; border-radius: 8px; margin-bottom: 16px; }
    table { width: 100%; border-collapse: collapse; font-size: 0.9rem; }
    th, td { text-align: left; padding: 10px 8px; border-bottom: 1px solid #eee; }
    th { color: #666; font-weight: 600; }
    .badge { display: inline-block; padding: 2px 8px; border-radius: 6px; font-size: 0.75rem; font-weight: 600; }
    .badge.on { background: #e8f5e9; color: #2e7d32; }
    .badge.off { background: #ffebee; color: #c62828; }
    .row { display: flex; gap: 8px; flex-wrap: wrap; }
    .row button { flex: 1; min-width: 100px; }
    .header-bar { color: #fff; text-align: center; padding: 32px 16px 8px; }
    .header-bar p { opacity: 0.85; margin: 8px 0 0; font-size: 0.9rem; }
    code { background: #f5f5f5; padding: 2px 6px; border-radius: 4px; font-size: 0.85rem; }
  </style>
</head>
<body>
  <div class="header-bar">
    <h1 style="color:#fff;margin:0;">INKAI Portal Admin</h1>
    <p>Hanya untuk pengelola sistem — jangan bagikan URL & kode akses ini.</p>
  </div>
  <div class="wrap">
    <div id="step-gate" class="card">
      <h1>Kode Akses Portal</h1>
      <p class="sub">Masukkan kode rahasia yang Anda set di Cloudflare (<code>ADMIN_PORTAL_KEY</code>).</p>
      <div id="gate-msg"></div>
      <label>Kode portal</label>
      <input type="password" id="portal-key" placeholder="Kode rahasia portal" autocomplete="off" />
      <button type="button" id="btn-gate">Buka Portal</button>
    </div>

    <div id="step-bootstrap" class="card hidden">
      <h1>Buat Admin Pertama</h1>
      <p class="sub">Belum ada user di database. Buat akun administrator Anda.</p>
      <div id="bootstrap-msg"></div>
      <label>Nama</label>
      <input id="bs-name" value="Administrator" />
      <label>Email</label>
      <input id="bs-email" type="email" placeholder="admin@inkai.com" />
      <label>Password (min. 8 karakter)</label>
      <input id="bs-pass" type="password" />
      <button type="button" id="btn-bootstrap">Buat Akun Admin</button>
    </div>

    <div id="step-login" class="card hidden">
      <h1>Login Admin</h1>
      <p class="sub">Kelola akun pengguna aplikasi INKAI.</p>
      <div id="login-msg"></div>
      <label>Email</label>
      <input id="login-email" type="email" />
      <label>Password</label>
      <input id="login-pass" type="password" />
      <button type="button" id="btn-login">Masuk</button>
    </div>

    <div id="step-dashboard" class="hidden">
      <div class="card">
        <div class="row" style="justify-content:space-between;align-items:center;margin-bottom:16px;">
          <div>
            <h1 style="margin:0;">Manajemen User</h1>
            <p class="sub" style="margin:4px 0 0;" id="admin-label"></p>
          </div>
          <button type="button" class="secondary" id="btn-logout">Keluar</button>
        </div>
        <div id="dash-msg"></div>
        <button type="button" id="btn-show-add">+ Tambah User</button>
      </div>

      <div id="form-add" class="card hidden">
        <h1 id="form-title">Tambah User</h1>
        <input type="hidden" id="edit-id" />
        <label>Nama</label>
        <input id="u-name" />
        <label>Email</label>
        <input id="u-email" type="email" />
        <label>Password <span id="pw-hint">(min. 8 karakter)</span></label>
        <input id="u-pass" type="password" />
        <label>Role</label>
        <select id="u-role">
          <option value="admin">Admin</option>
          <option value="pengurus_kabupaten">Pengurus Kabupaten</option>
          <option value="pengurus_dojo">Pengurus Dojo</option>
          <option value="pelatih">Pelatih</option>
          <option value="orang_tua">Orang Tua</option>
        </select>
        <label>Dojo ID (opsional)</label>
        <input id="u-dojo-id" placeholder="d1" />
        <label>Nama Dojo (opsional)</label>
        <input id="u-dojo-name" />
        <label><input type="checkbox" id="u-active" checked /> Akun aktif</label>
        <div class="row" style="margin-top:16px;">
          <button type="button" id="btn-save-user">Simpan</button>
          <button type="button" class="secondary" id="btn-cancel-form">Batal</button>
        </div>
      </div>

      <div class="card">
        <table>
          <thead>
            <tr><th>Nama</th><th>Email</th><th>Role</th><th>Dojo</th><th>Status</th><th></th></tr>
          </thead>
          <tbody id="users-tbody"></tbody>
        </table>
      </div>
    </div>
  </div>
<script>
const API = location.origin;
const LS_PORTAL = 'inkai_portal_ok';
const LS_TOKEN = 'inkai_admin_token';

function $(id) { return document.getElementById(id); }
function show(id) { $(id).classList.remove('hidden'); }
function hide(id) { $(id).classList.add('hidden'); }
function msg(el, text, ok) {
  el.innerHTML = text ? '<div class="' + (ok ? 'ok' : 'err') + '">' + text + '</div>' : '';
}

async function api(path, opts = {}) {
  const headers = { 'Content-Type': 'application/json', ...(opts.headers || {}) };
  const token = localStorage.getItem(LS_TOKEN);
  if (token) headers['Authorization'] = 'Bearer ' + token;
  const res = await fetch(API + path, { ...opts, headers });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.message || res.statusText);
  return data;
}

$('btn-gate').onclick = async () => {
  const key = $('portal-key').value;
  try {
    await api('/api/portal/verify', {
      method: 'POST',
      body: JSON.stringify({ key }),
      headers: { 'X-Portal-Key': key },
    });
    localStorage.setItem(LS_PORTAL, '1');
    localStorage.setItem('inkai_portal_key', key);
    hide('step-gate');
    await initAfterGate();
  } catch (e) {
    msg($('gate-msg'), e.message, false);
  }
};

async function portalFetch(path, opts = {}) {
  const portalKey = localStorage.getItem('inkai_portal_key') || '';
  const headers = { 'Content-Type': 'application/json', 'X-Portal-Key': portalKey, ...(opts.headers || {}) };
  const res = await fetch(API + path, { ...opts, headers });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.message || res.statusText);
  return data;
}

async function initAfterGate() {
  const token = localStorage.getItem(LS_TOKEN);
  if (token) {
    try {
      const me = await api('/api/auth/me');
      $('admin-label').textContent = me.user.name + ' · ' + me.user.email;
      show('step-dashboard');
      await loadUsers();
      return;
    } catch (_) { localStorage.removeItem(LS_TOKEN); }
  }

  const st = await portalFetch('/api/auth/setup-status');
  if (st.needs_bootstrap) {
    show('step-bootstrap');
  } else {
    show('step-login');
  }
}

$('btn-bootstrap').onclick = async () => {
  const portalKey = localStorage.getItem('inkai_portal_key') || '';
  try {
    await fetch(API + '/api/auth/bootstrap', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-Portal-Key': portalKey },
      body: JSON.stringify({
        name: $('bs-name').value,
        email: $('bs-email').value,
        password: $('bs-pass').value,
      }),
    }).then(async r => {
      const d = await r.json();
      if (!r.ok) throw new Error(d.message);
    });
    msg($('bootstrap-msg'), 'Admin dibuat. Silakan login.', true);
    hide('step-bootstrap');
    show('step-login');
  } catch (e) {
    msg($('bootstrap-msg'), e.message, false);
  }
};

$('btn-login').onclick = async () => {
  try {
    const d = await api('/api/auth/login', {
      method: 'POST',
      body: JSON.stringify({
        email: $('login-email').value,
        password: $('login-pass').value,
      }),
    });
    if (d.user.role !== 'admin') throw new Error('Akun ini bukan admin. Gunakan portal hanya untuk admin.');
    localStorage.setItem(LS_TOKEN, d.token);
    $('admin-label').textContent = d.user.name + ' · ' + d.user.email;
    hide('step-login');
    show('step-dashboard');
    await loadUsers();
  } catch (e) {
    msg($('login-msg'), e.message, false);
  }
};

$('btn-logout').onclick = async () => {
  try { await api('/api/auth/logout', { method: 'POST' }); } catch (_) {}
  localStorage.removeItem(LS_TOKEN);
  hide('step-dashboard');
  show('step-login');
};

async function loadUsers() {
  const d = await api('/api/users');
  const tbody = $('users-tbody');
  tbody.innerHTML = '';
  for (const u of d.data) {
    const tr = document.createElement('tr');
    tr.innerHTML = '<td>' + esc(u.name) + '</td><td>' + esc(u.email) + '</td><td>' + esc(u.role_label || u.role) +
      '</td><td>' + esc(u.dojo_name || '-') + '</td><td><span class="badge ' + (u.is_active ? 'on">Aktif' : 'off">Nonaktif') +
      '</span></td><td><button class="secondary" data-edit="' + u.id + '">Edit</button> ' +
      '<button class="danger" data-del="' + u.id + '">Hapus</button></td>';
    tbody.appendChild(tr);
  }
  tbody.querySelectorAll('[data-edit]').forEach(btn => btn.onclick = () => editUser(btn.dataset.edit, d.data));
  tbody.querySelectorAll('[data-del]').forEach(btn => btn.onclick = () => delUser(btn.dataset.del));
}

function esc(s) { const d = document.createElement('div'); d.textContent = s; return d.innerHTML; }

function editUser(id, list) {
  const u = list.find(x => x.id === id);
  if (!u) return;
  $('form-title').textContent = 'Edit User';
  $('edit-id').value = id;
  $('u-name').value = u.name;
  $('u-email').value = u.email;
  $('u-email').disabled = true;
  $('u-pass').value = '';
  $('pw-hint').textContent = '(kosongkan jika tidak diubah)';
  $('u-role').value = u.role;
  $('u-dojo-id').value = u.dojo_id || '';
  $('u-dojo-name').value = u.dojo_name || '';
  $('u-active').checked = u.is_active;
  show('form-add');
}

$('btn-show-add').onclick = () => {
  $('form-title').textContent = 'Tambah User';
  $('edit-id').value = '';
  $('u-name').value = '';
  $('u-email').value = '';
  $('u-email').disabled = false;
  $('u-pass').value = '';
  $('pw-hint').textContent = '(min. 8 karakter)';
  $('u-role').value = 'pengurus_dojo';
  $('u-dojo-id').value = '';
  $('u-dojo-name').value = '';
  $('u-active').checked = true;
  show('form-add');
};

$('btn-cancel-form').onclick = () => hide('form-add');

$('btn-save-user').onclick = async () => {
  const id = $('edit-id').value;
  const body = {
    name: $('u-name').value,
    email: $('u-email').value,
    role: $('u-role').value,
    dojo_id: $('u-dojo-id').value || null,
    dojo_name: $('u-dojo-name').value || null,
    is_active: $('u-active').checked,
  };
  if ($('u-pass').value) body.password = $('u-pass').value;
  try {
    if (id) {
      await api('/api/users/' + id, { method: 'PUT', body: JSON.stringify(body) });
    } else {
      if (!$('u-pass').value) throw new Error('Password wajib untuk user baru');
      body.password = $('u-pass').value;
      await api('/api/users', { method: 'POST', body: JSON.stringify(body) });
    }
    hide('form-add');
    msg($('dash-msg'), 'User disimpan.', true);
    await loadUsers();
  } catch (e) {
    msg($('dash-msg'), e.message, false);
  }
};

async function delUser(id) {
  if (!confirm('Hapus user ini?')) return;
  try {
    await api('/api/users/' + id, { method: 'DELETE' });
    await loadUsers();
  } catch (e) {
    msg($('dash-msg'), e.message, false);
  }
}

if (localStorage.getItem(LS_PORTAL) === '1') {
  hide('step-gate');
  initAfterGate();
}
</script>
</body>
</html>`
