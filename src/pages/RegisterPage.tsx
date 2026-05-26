import { useState } from "react";
import bgImage from "../assets/bg.png";
import logoImage from "../assets/Logo.png";
import "./LoginPage.css";
import "./RegisterPage.css";
import { apiUrl } from "../config";
import { portalRequest } from "../tauriApi";

interface RegisterPageProps {
  onBack: () => void;
}

// ── Tipe & Konfigurasi Role ─────────────────────────────────────────────────

interface RoleConfig {
  key: string;
  label: string;
  icon: string;
  description: string;
  color: string;
}

const ROLES: RoleConfig[] = [
  {
    key: "pengurus_cabang",
    label: "Pengurus Cabang",
    icon: "🏛️",
    description: "Ketua, sekretaris, atau bendahara cabang INKAI",
    color: "#9B1B1B",
  },
  {
    key: "pelatih",
    label: "Pelatih Dojo",
    icon: "🥋",
    description: "Instruktur atau asisten pelatih di dojo",
    color: "#C0392B",
  },
  {
    key: "orang_tua",
    label: "Orang Tua / Wali",
    icon: "👨‍👩‍👧",
    description: "Wali atlet yang memantau perkembangan anak",
    color: "#E74C3C",
  },
];

// ── Ikon SVG ────────────────────────────────────────────────────────────────

function UserIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
      <circle cx="12" cy="7" r="4"/>
    </svg>
  );
}

function MailIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <rect x="2" y="4" width="20" height="16" rx="2"/>
      <polyline points="2,4 12,13 22,4"/>
    </svg>
  );
}

function PhoneIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07A19.5 19.5 0 0 1 4.69 12 19.79 19.79 0 0 1 1.62 3.38 2 2 0 0 1 3.6 1.2h3a2 2 0 0 1 2 1.72c.127.96.361 1.903.7 2.81a2 2 0 0 1-.45 2.11L7.91 8.79a16 16 0 0 0 6.29 6.29l.96-.96a2 2 0 0 1 2.11-.45c.907.339 1.85.573 2.81.7A2 2 0 0 1 22 16.92z"/>
    </svg>
  );
}

function LockIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
      <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
    </svg>
  );
}

function HomeIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>
      <polyline points="9 22 9 12 15 12 15 22"/>
    </svg>
  );
}

function ArrowLeftIcon() {
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="15 18 9 12 15 6"/>
    </svg>
  );
}

// ── Komponen Utama ───────────────────────────────────────────────────────────

export default function RegisterPage({ onBack }: RegisterPageProps) {
  // Menggunakan array untuk menampung beberapa peran yang dipilih
  const [selectedRoleKeys, setSelectedRoleKeys] = useState<string[]>([]);
  const [step, setStep] = useState<"pilih" | "isi" | "sukses">("pilih");

  // Form fields (shared)
  const [formNama, setFormNama] = useState("");
  const [formEmail, setFormEmail] = useState("");
  const [formPhone, setFormPhone] = useState("");
  const [formPassword, setFormPassword] = useState("");
  const [formKonfirmasi, setFormKonfirmasi] = useState("");

  // Fields khusus Pengurus
  const [formJabatan, setFormJabatan] = useState("");
  const [formDojoPengurus, setFormDojoPengurus] = useState("");

  // Fields khusus Pelatih
  const [formDojoPelatih, setFormDojoPelatih] = useState("");
  const [formSertifikasi, setFormSertifikasi] = useState("");

  // Fields khusus Orang Tua
  const [formNamaAtlet, setFormNamaAtlet] = useState("");
  const [formDojoAtlet, setFormDojoAtlet] = useState("");

  const [isLoading, setIsLoading] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [showPassword, setShowPassword] = useState(false);

  // ── Handlers ──────────────────────────────────────────────────────────────

  function toggleRoleSelection(key: string) {
    setSelectedRoleKeys((prev) =>
      prev.includes(key) ? prev.filter((k) => k !== key) : [...prev, key]
    );
  }

  function handleLanjutkan() {
    if (selectedRoleKeys.length === 0) {
      setErrorMsg("Silakan pilih minimal satu peran sebelum melanjutkan.");
      return;
    }
    setErrorMsg(null);
    setStep("isi");
  }

  function kembaliPilihRole() {
    setStep("pilih");
    setErrorMsg(null);
    resetForm();
  }

  function resetForm() {
    setFormNama(""); setFormEmail(""); setFormPhone("");
    setFormPassword(""); setFormKonfirmasi("");
    setFormJabatan(""); setFormDojoPengurus(""); setFormDojoPelatih(""); setFormSertifikasi("");
    setFormNamaAtlet(""); setFormDojoAtlet("");
  }

  async function handleDaftar(e: React.FormEvent) {
    e.preventDefault();
    setErrorMsg(null);

    if (!formNama.trim() || !formEmail.trim() || !formPassword.trim() || !formPhone.trim()) {
      setErrorMsg("Mohon lengkapi semua kolom wajib bertanda bintang (*).");
      return;
    }
    if (formPassword !== formKonfirmasi) {
      setErrorMsg("Kata sandi dan konfirmasi kata sandi tidak cocok.");
      return;
    }
    if (formPassword.length < 6) {
      setErrorMsg("Kata sandi minimal 6 karakter.");
      return;
    }

    setIsLoading(true);

    // Menerjemahkan key internal ke format label peran di D1 SQLite
    const rolesMap: { [key: string]: string } = {
      pengurus_cabang: "Pengurus",
      pelatih: "Pelatih",
      orang_tua: "Orang Tua"
    };

    const rolesString = selectedRoleKeys.map(k => rolesMap[k]).join(", ");

    const payload: any = {
      name: formNama.trim(),
      email: formEmail.trim().toLowerCase(),
      password: formPassword,
      role: rolesString, // Contoh: "Pelatih, Orang Tua" atau "Pengurus, Pelatih"
      phone: formPhone.trim(),
      is_active: 0, // Menunggu persetujuan admin
      extra: {
        selected_roles: selectedRoleKeys,
        pengurus: selectedRoleKeys.includes("pengurus_cabang") ? { jabatan: formJabatan, dojo: formDojoPengurus } : null,
        pelatih: selectedRoleKeys.includes("pelatih") ? { sertifikasi: formSertifikasi, dojo: formDojoPelatih } : null,
        orang_tua: selectedRoleKeys.includes("orang_tua") ? { nama_atlet: formNamaAtlet, dojo_atlet: formDojoAtlet } : null,
      },
    };

    try {
      await portalRequest(apiUrl("/api/register"), {
        method: "POST",
        body: payload,
      });
      setStep("sukses");
    } catch (err: unknown) {
      console.error("Registration network error:", err);
      const message = err instanceof Error ? err.message : "Pendaftaran gagal. Silakan coba lagi atau hubungi administrator.";
      setErrorMsg(message || "Pendaftaran gagal. Silakan coba lagi atau hubungi administrator.");
    } finally {
      setIsLoading(false);
    }
  }

  // ── Helper Label Peran Terpilih ───────────────────────────────────────────

  function getSelectedRolesLabel() {
    return selectedRoleKeys
      .map((k) => ROLES.find((r) => r.key === k)?.label)
      .filter(Boolean)
      .join(" & ");
  }

  // ── Render ─────────────────────────────────────────────────────────────────

  return (
    <div className="lp-root">
      {/* Panel Kiri – Banner */}
      <div className="lp-banner" style={{ backgroundImage: `url(${bgImage})` }}>
        <div className="lp-banner-overlay" />
        <div className="lp-banner-content">
          <div className="lp-banner-header">
            <div className="lp-logo-circle">
              <img src={logoImage} alt="INKAI" className="lp-logo-img" />
            </div>
            <div className="lp-app-name">
              <span className="lp-app-name-main">Portal</span>
              <span className="lp-app-name-sub">INKAI</span>
            </div>
          </div>

          <div className="lp-banner-spacer" />

          {/* Keterangan Peran */}
          <div className="rp-role-info">
            <p style={{ color: "rgba(255,255,255,0.7)", fontSize: "13px", marginBottom: "20px", fontWeight: "600", letterSpacing: "1px", textTransform: "uppercase" }}>
              Peran yang Dapat Anda Daftarkan:
            </p>
            {ROLES.map((r) => (
              <div key={r.key} className="rp-role-badge" style={{ opacity: selectedRoleKeys.includes(r.key) ? 1 : 0.6 }}>
                <span style={{ fontSize: "20px" }}>{r.icon}</span>
                <div>
                  <p style={{ margin: 0, color: "#fff", fontWeight: "700", fontSize: "14px" }}>{r.label}</p>
                  <p style={{ margin: 0, color: "rgba(255,255,255,0.6)", fontSize: "11px" }}>{r.description}</p>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Panel Kanan – Form */}
      <div className="lp-form-panel">
        <div className="lp-form-container" style={{ maxWidth: step === "pilih" ? "520px" : "500px" }}>

          {/* ── STEP 1: Pilih Role (Multi-Select) ── */}
          {step === "pilih" && (
            <div style={{ animation: "fadeIn 0.3s ease-out" }}>
              <h1 className="lp-form-title">Buat Akun Baru</h1>
              <p className="lp-form-subtitle">
                Anda dapat memilih **satu atau lebih dari tiga peran** sekaligus sesuai dengan kedudukan Anda di INKAI.
              </p>

              {errorMsg && (
                <div className="lp-error-banner" style={{ marginBottom: "16px" }}>⚠️ {errorMsg}</div>
              )}

              <div className="rp-role-cards">
                {ROLES.map((role) => {
                  const isChecked = selectedRoleKeys.includes(role.key);
                  return (
                    <button
                      key={role.key}
                      className="rp-role-card"
                      onClick={() => toggleRoleSelection(role.key)}
                      type="button"
                      style={{
                        borderColor: isChecked ? "#9B1B1B" : "#E5E7EB",
                        backgroundColor: isChecked ? "#FFF5F5" : "#fff",
                        boxShadow: isChecked ? "0 4px 16px rgba(155, 27, 27, 0.08)" : "0 2px 8px rgba(0, 0, 0, 0.04)"
                      }}
                    >
                      <div className="rp-role-card-icon" style={{ backgroundColor: `${role.color}12`, color: role.color }}>
                        {role.icon}
                      </div>
                      <div className="rp-role-card-text">
                        <strong>{role.label}</strong>
                        <span>{role.description}</span>
                      </div>
                      {/* Checkbox Indicators */}
                      <div style={{
                        width: "22px",
                        height: "22px",
                        borderRadius: "6px",
                        border: `2px solid ${isChecked ? "#9B1B1B" : "#D1D5DB"}`,
                        backgroundColor: isChecked ? "#9B1B1B" : "transparent",
                        display: "flex",
                        alignItems: "center",
                        justifyContent: "center",
                        color: "#fff",
                        fontSize: "12px",
                        fontWeight: "bold",
                        transition: "all 0.15s"
                      }}>
                        {isChecked && "✓"}
                      </div>
                    </button>
                  );
                })}
              </div>

              {/* Tombol Lanjutkan */}
              <button
                type="button"
                className="lp-submit-btn"
                onClick={handleLanjutkan}
                disabled={selectedRoleKeys.length === 0}
                style={{ marginTop: "24px" }}
              >
                Lanjutkan Pendaftaran
              </button>

              <div style={{ marginTop: "20px", textAlign: "center" }}>
                <span className="lp-register-text">Sudah punya akun? </span>
                <button type="button" className="lp-register-btn" onClick={onBack}>
                  Masuk sekarang
                </button>
              </div>
            </div>
          )}

          {/* ── STEP 2: Isi Form (Dinamis Berdasarkan Centang Peran) ── */}
          {step === "isi" && selectedRoleKeys.length > 0 && (
            <div style={{ animation: "fadeIn 0.3s ease-out" }}>
              <button
                type="button"
                onClick={kembaliPilihRole}
                className="rp-back-btn"
              >
                <ArrowLeftIcon /> Ganti Pilihan Peran
              </button>

              <div style={{ display: "flex", flexWrap: "wrap", gap: "8px", marginBottom: "12px" }}>
                {selectedRoleKeys.map((key) => {
                  const r = ROLES.find(role => role.key === key);
                  if (!r) return null;
                  return (
                    <div key={key} className="rp-selected-role-badge">
                      <span>{r.icon}</span>
                      <span style={{ fontWeight: "700", color: r.color }}>{r.label}</span>
                    </div>
                  );
                })}
              </div>

              <h1 className="lp-form-title">Lengkapi Data Akun</h1>
              <p className="lp-form-subtitle">
                Isi form terpadu di bawah ini. Akun akan langsung aktif setelah disetujui Admin.
              </p>

              {errorMsg && (
                <div className="lp-error-banner">⚠️ {errorMsg}</div>
              )}

              <form className="lp-form" onSubmit={handleDaftar} noValidate>
                {/* ── SEKSI 1: DATA UTAMA AKUN ── */}
                <h3 style={{ fontSize: "14px", fontWeight: "700", color: "#9B1B1B", margin: "10px 0 16px 0", textTransform: "uppercase", letterSpacing: "0.5px" }}>
                  1. Informasi Akun Login
                </h3>

                {/* Nama Lengkap */}
                <div className="lp-field-group">
                  <label className="lp-label">Nama Lengkap Anda *</label>
                  <div className="lp-input-wrapper">
                    <span className="lp-input-icon"><UserIcon /></span>
                    <input
                      className="lp-input"
                      type="text"
                      placeholder="Masukkan nama lengkap Anda"
                      value={formNama}
                      onChange={(e) => setFormNama(e.target.value)}
                      autoComplete="name"
                      required
                    />
                  </div>
                </div>

                {/* Email */}
                <div className="lp-field-group">
                  <label className="lp-label">Alamat Email Login *</label>
                  <div className="lp-input-wrapper">
                    <span className="lp-input-icon"><MailIcon /></span>
                    <input
                      className="lp-input"
                      type="email"
                      placeholder="contoh@email.com (Untuk masuk portal)"
                      value={formEmail}
                      onChange={(e) => setFormEmail(e.target.value)}
                      autoComplete="email"
                      required
                    />
                  </div>
                </div>

                {/* No. HP */}
                <div className="lp-field-group">
                  <label className="lp-label">Nomor Handphone Aktif *</label>
                  <div className="lp-input-wrapper">
                    <span className="lp-input-icon"><PhoneIcon /></span>
                    <input
                      className="lp-input"
                      type="tel"
                      placeholder="08xxxxxxxxxx (Untuk kontak resmi)"
                      value={formPhone}
                      onChange={(e) => setFormPhone(e.target.value)}
                      autoComplete="tel"
                      required
                    />
                  </div>
                </div>

                {/* ── SEKSI 2: DATA KHUSUS PERAN (RENDER DINAMIS) ── */}
                <h3 style={{ fontSize: "14px", fontWeight: "700", color: "#9B1B1B", margin: "24px 0 16px 0", textTransform: "uppercase", letterSpacing: "0.5px" }}>
                  2. Informasi Detail Peran Anda
                </h3>

                {/* Seksi Detail Pengurus Cabang */}
                {selectedRoleKeys.includes("pengurus_cabang") && (
                  <div style={{ backgroundColor: "#F9FAFB", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", marginBottom: "16px" }}>
                    <div style={{ display: "flex", alignItems: "center", gap: "8px", marginBottom: "12px" }}>
                      <span style={{ fontSize: "18px" }}>🏛️</span>
                      <strong style={{ fontSize: "13px", color: "#111827" }}>Data Pengurus Cabang</strong>
                    </div>
                    <div className="lp-field-group" style={{ marginBottom: "12px" }}>
                      <label className="lp-label" style={{ fontSize: "12px" }}>Jabatan Kepengurusan</label>
                      <div className="lp-input-wrapper">
                        <span className="lp-input-icon">🏅</span>
                        <input
                          className="lp-input"
                          type="text"
                          placeholder="cth: Ketua, Sekretaris Umum, Bendahara"
                          value={formJabatan}
                          onChange={(e) => setFormJabatan(e.target.value)}
                        />
                      </div>
                    </div>
                    <div className="lp-field-group" style={{ marginBottom: 0 }}>
                      <label className="lp-label" style={{ fontSize: "12px" }}>Nama Cabang / Wilayah Kepengurusan</label>
                      <div className="lp-input-wrapper">
                        <span className="lp-input-icon"><HomeIcon /></span>
                        <input
                          className="lp-input"
                          type="text"
                          placeholder="cth: Cabang Jakarta Selatan"
                          value={formDojoPengurus}
                          onChange={(e) => setFormDojoPengurus(e.target.value)}
                        />
                      </div>
                    </div>
                  </div>
                )}

                {/* Seksi Detail Pelatih Dojo */}
                {selectedRoleKeys.includes("pelatih") && (
                  <div style={{ backgroundColor: "#F9FAFB", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", marginBottom: "16px" }}>
                    <div style={{ display: "flex", alignItems: "center", gap: "8px", marginBottom: "12px" }}>
                      <span style={{ fontSize: "18px" }}>🥋</span>
                      <strong style={{ fontSize: "13px", color: "#111827" }}>Data Pelatih Dojo</strong>
                    </div>
                    <div className="lp-field-group" style={{ marginBottom: "12px" }}>
                      <label className="lp-label" style={{ fontSize: "12px" }}>Nama Dojo yang Dilatih</label>
                      <div className="lp-input-wrapper">
                        <span className="lp-input-icon"><HomeIcon /></span>
                        <input
                          className="lp-input"
                          type="text"
                          placeholder="cth: Dojo Sumber Agung"
                          value={formDojoPelatih}
                          onChange={(e) => setFormDojoPelatih(e.target.value)}
                        />
                      </div>
                    </div>
                    <div className="lp-field-group" style={{ marginBottom: 0 }}>
                      <label className="lp-label" style={{ fontSize: "12px" }}>Tingkat Sertifikasi Kepelatihan</label>
                      <select
                        className="lp-input"
                        style={{ paddingLeft: "14px" }}
                        value={formSertifikasi}
                        onChange={(e) => setFormSertifikasi(e.target.value)}
                      >
                        <option value="">-- Pilih Tingkat --</option>
                        <option value="Pelatih Pemula">Pelatih Pemula</option>
                        <option value="Pelatih Madya">Pelatih Madya</option>
                        <option value="Pelatih Utama">Pelatih Utama</option>
                        <option value="Wasit">Wasit / Juri Cabang</option>
                      </select>
                    </div>
                  </div>
                )}

                {/* Seksi Detail Orang Tua / Wali */}
                {selectedRoleKeys.includes("orang_tua") && (
                  <div style={{ backgroundColor: "#F9FAFB", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", marginBottom: "16px" }}>
                    <div style={{ display: "flex", alignItems: "center", gap: "8px", marginBottom: "12px" }}>
                      <span style={{ fontSize: "18px" }}>👨‍👩‍👧</span>
                      <strong style={{ fontSize: "13px", color: "#111827" }}>Data Orang Tua / Wali Atlet</strong>
                    </div>
                    <div className="lp-field-group" style={{ marginBottom: "12px" }}>
                      <label className="lp-label" style={{ fontSize: "12px" }}>Nama Lengkap Atlet (Anak/Wali Anda)</label>
                      <div className="lp-input-wrapper">
                        <span className="lp-input-icon"><UserIcon /></span>
                        <input
                          className="lp-input"
                          type="text"
                          placeholder="Nama lengkap anak/atlet binaan Anda"
                          value={formNamaAtlet}
                          onChange={(e) => setFormNamaAtlet(e.target.value)}
                        />
                      </div>
                    </div>
                    <div className="lp-field-group" style={{ marginBottom: 0 }}>
                      <label className="lp-label" style={{ fontSize: "12px" }}>Dojo Tempat Anak Latihan</label>
                      <div className="lp-input-wrapper">
                        <span className="lp-input-icon"><HomeIcon /></span>
                        <input
                          className="lp-input"
                          type="text"
                          placeholder="cth: Dojo GOR Pancasila"
                          value={formDojoAtlet}
                          onChange={(e) => setFormDojoAtlet(e.target.value)}
                        />
                      </div>
                    </div>
                  </div>
                )}

                {/* ── SEKSI 3: KATA SANDI LOGIN ── */}
                <h3 style={{ fontSize: "14px", fontWeight: "700", color: "#9B1B1B", margin: "24px 0 16px 0", textTransform: "uppercase", letterSpacing: "0.5px" }}>
                  3. Keamanan Akun
                </h3>

                {/* Kata Sandi */}
                <div className="lp-field-group">
                  <label className="lp-label">Kata Sandi Baru *</label>
                  <div className="lp-input-wrapper">
                    <span className="lp-input-icon"><LockIcon /></span>
                    <input
                      className="lp-input"
                      type={showPassword ? "text" : "password"}
                      placeholder="Minimal 6 karakter"
                      value={formPassword}
                      onChange={(e) => setFormPassword(e.target.value)}
                      autoComplete="new-password"
                      required
                    />
                    <button
                      type="button"
                      className="lp-eye-btn"
                      onClick={() => setShowPassword((v) => !v)}
                      title={showPassword ? "Sembunyikan" : "Tampilkan"}
                    >
                      {showPassword ? "🙈" : "👁️"}
                    </button>
                  </div>
                </div>

                {/* Konfirmasi Kata Sandi */}
                <div className="lp-field-group">
                  <label className="lp-label">Konfirmasi Kata Sandi Baru *</label>
                  <div className="lp-input-wrapper">
                    <span className="lp-input-icon"><LockIcon /></span>
                    <input
                      className="lp-input"
                      type={showPassword ? "text" : "password"}
                      placeholder="Ulangi kata sandi di atas"
                      value={formKonfirmasi}
                      onChange={(e) => setFormKonfirmasi(e.target.value)}
                      autoComplete="new-password"
                      required
                    />
                  </div>
                </div>

                {/* Catatan Persetujuan */}
                <div className="rp-info-note">
                  <span>ℹ️</span>
                  <span>Akun Anda akan berstatus <strong>Menunggu Persetujuan</strong>. Administrator INKAI akan meninjau dan mengaktifkan akun Anda dalam waktu dekat.</span>
                </div>

                {/* Tombol Daftar */}
                <button
                  type="submit"
                  className="lp-submit-btn"
                  disabled={isLoading}
                  style={{ marginTop: "8px" }}
                >
                  {isLoading ? <span className="lp-spinner" /> : "Kirim Pengajuan Pendaftaran"}
                </button>

                <div style={{ textAlign: "center", marginTop: "16px" }}>
                  <span className="lp-register-text">Sudah punya akun? </span>
                  <button type="button" className="lp-register-btn" onClick={onBack}>
                    Masuk sekarang
                  </button>
                </div>
              </form>
            </div>
          )}

          {/* ── STEP 3: Sukses ── */}
          {step === "sukses" && (
            <div className="rp-sukses" style={{ animation: "fadeIn 0.4s ease-out" }}>
              <div className="rp-sukses-icon">✅</div>
              <h1 className="lp-form-title" style={{ textAlign: "center", marginTop: "16px" }}>
                Pendaftaran Berhasil!
              </h1>
              <p style={{ color: "#636E72", textAlign: "center", lineHeight: "1.7", marginBottom: "24px" }}>
                Permintaan registrasi akun Anda telah berhasil direkam. <br />
                Pihak Administrator akan segera memverifikasi dan menyetujui peran ganda Anda dalam waktu dekat.
              </p>
              <div className="rp-sukses-card">
                <div><span>📧 Email Login</span><strong>{formEmail}</strong></div>
                <div><span>🏷️ Peran Terpilih</span><strong>{getSelectedRolesLabel()}</strong></div>
                <div><span>⏳ Status Akun</span><strong style={{ color: "#F59E0B" }}>Menunggu Verifikasi Admin</strong></div>
              </div>
              <button
                type="button"
                className="lp-submit-btn"
                onClick={onBack}
                style={{ marginTop: "24px" }}
              >
                Kembali ke Halaman Masuk
              </button>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
