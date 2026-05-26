import { useState } from "react";
import { createUserWithEmailAndPassword, updateProfile, signInWithEmailAndPassword } from "firebase/auth";
import { auth } from "../firebase";
import bgImage from "../assets/bg.png";
import logoImage from "../assets/Logo.png";
import { apiUrl } from "../config";
import { portalRequest } from "../tauriApi";
import "./LoginPage.css";
import "./SetupAdminPage.css";

interface SetupAdminPageProps {
  onSuccess: () => void;
  onBack: () => void;
}

export default function SetupAdminPage({ onSuccess, onBack }: SetupAdminPageProps) {
  const [fullName, setFullName] = useState("");
  const [jabatan, setJabatan] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState(false);

  async function handleSetup(e: React.FormEvent) {
    e.preventDefault();
    setError("");

    if (!fullName.trim() || !jabatan.trim() || !email.trim() || !password || !confirmPassword) {
      setError("Semua kolom wajib diisi.");
      return;
    }
    if (password !== confirmPassword) {
      setError("Konfirmasi kata sandi tidak cocok.");
      return;
    }
    if (password.length < 6) {
      setError("Kata sandi minimal 6 karakter.");
      return;
    }

    setIsLoading(true);
    sessionStorage.setItem("is_registering", "true");

    try {
      let uid = "";
      try {
        const userCredential = await createUserWithEmailAndPassword(auth, email, password);
        await updateProfile(userCredential.user, { displayName: fullName });
        uid = userCredential.user.uid;
      } catch (err: any) {
        if (err.code === "auth/email-already-in-use") {
          // Fallback: Jika email sudah terdaftar di Firebase, coba login dengan password ini.
          // Jika login berhasil, berarti password benar dan kita bisa mendaftarkan user ke database lokal D1.
          try {
            const loginCredential = await signInWithEmailAndPassword(auth, email, password);
            await updateProfile(loginCredential.user, { displayName: fullName });
            uid = loginCredential.user.uid;
          } catch (loginErr) {
            // Jika login gagal (password salah), lempar error email sudah terdaftar yang asli
            throw err;
          }
        } else {
          throw err;
        }
      }

      // Synchronize with local database
      const syncResText = await portalRequest<string>(apiUrl("/api/auth/register-admin"), {
        method: "POST",
        body: {
          id: uid,
          email: email,
          name: fullName,
          password: password,
        },
        raw: true,
      });

      let responseText = syncResText || "";
      let syncStatusOk = true;

      try {
        const syncJson = JSON.parse(responseText);
        syncStatusOk = syncJson.success !== false;
      } catch {
        syncStatusOk = true;
      }

      if (!syncStatusOk) {
        let errMessage = "Gagal sinkronisasi data ke database lokal.";
        try {
          const errJson = JSON.parse(responseText);
          errMessage = errJson.message || errMessage;
        } catch (e) {
          errMessage = responseText || errMessage;
        }
        throw new Error(errMessage);
      }

      sessionStorage.removeItem("is_registering");
      setSuccess(true);
      setTimeout(() => {
        onSuccess();
      }, 2500);
    } catch (err: any) {
      sessionStorage.removeItem("is_registering");
      let msg = "Gagal membuat akun. Silakan coba lagi.";
      if (err.code === "auth/email-already-in-use") msg = "Email ini sudah terdaftar. Masukkan kata sandi yang sesuai untuk menyinkronkan akun.";
      else if (err.code === "auth/invalid-email") msg = "Format email tidak valid.";
      else if (err.code === "auth/weak-password") msg = "Kata sandi terlalu lemah, gunakan minimal 6 karakter.";
      else if (err.message) msg = err.message;
      setError(msg);
    } finally {
      setIsLoading(false);
    }
  }

  return (
    <div className="lp-root">
      {/* Left Banner */}
      <div className="lp-banner" style={{ backgroundImage: `url(${bgImage})` }}>
        <div className="lp-banner-overlay" />
        <div className="lp-banner-content">
          <div className="lp-banner-header">
            <div className="lp-logo-circle">
              <img src={logoImage} alt="INKAI Logo" className="lp-logo-img" />
            </div>
            <div className="lp-app-name">
              <span className="lp-app-name-main">INKAI KABUPATEN</span>
              <span className="lp-app-name-sub">PASURUAN</span>
            </div>
          </div>
          <div className="lp-banner-spacer" />
          <div className="setup-banner-info">
            <div className="setup-step-badge">LANGKAH 1 / 1</div>
            <h2 className="setup-banner-title">Inisialisasi Sistem</h2>
            <p className="setup-banner-desc">
              Buat akun Administrator utama untuk pertama kali. Akun ini akan menjadi pemegang kendali penuh atas seluruh sistem INKAI.
            </p>
            <div className="setup-tips">
              <div className="setup-tip-item">🔐 Gunakan email aktif yang dapat diakses</div>
              <div className="setup-tip-item">🔑 Simpan kata sandi di tempat yang aman</div>
              <div className="setup-tip-item">⚡ Proses ini hanya dilakukan sekali</div>
            </div>
          </div>
        </div>
      </div>

      {/* Right Form */}
      <div className="lp-form-panel">
        <div className="lp-form-container">
          {success ? (
            <div className="setup-success-screen">
              <div className="setup-success-icon">✅</div>
              <h2>Akun Admin Berhasil Dibuat!</h2>
              <p>Selamat datang, <strong>{fullName}</strong>!</p>
              <p className="setup-success-sub">Anda akan diarahkan ke halaman login secara otomatis...</p>
            </div>
          ) : (
            <form onSubmit={handleSetup} className="lp-form">
              <div className="setup-header">
                <button type="button" className="setup-back-btn" onClick={onBack}>
                  ← Kembali ke Login
                </button>
                <h1 className="lp-form-title">Buat Akun Admin Utama</h1>
                <p className="lp-form-subtitle">Lengkapi data berikut untuk memulai sistem INKAI</p>
              </div>

              {error && <div className="lp-error-banner">{error}</div>}

              <div className="lp-field-group">
                <label className="lp-label">Nama Lengkap *</label>
                <div className="lp-input-wrapper">
                  <span className="lp-input-icon">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/>
                      <circle cx="12" cy="7" r="4"/>
                    </svg>
                  </span>
                  <input
                    className="lp-input"
                    type="text"
                    placeholder="Contoh: Sensei Kim Hariyono"
                    value={fullName}
                    onChange={(e) => setFullName(e.target.value)}
                    required
                  />
                </div>
              </div>

              <div className="lp-field-group">
                <label className="lp-label">Jabatan *</label>
                <div className="lp-input-wrapper">
                  <span className="lp-input-icon">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <rect x="2" y="7" width="20" height="14" rx="2"/>
                      <path d="M16 7V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v2"/>
                    </svg>
                  </span>
                  <input
                    className="lp-input"
                    type="text"
                    placeholder="Contoh: Ketua Bidang Pembinaan Prestasi"
                    value={jabatan}
                    onChange={(e) => setJabatan(e.target.value)}
                    required
                  />
                </div>
              </div>

              <div className="lp-field-group">
                <label className="lp-label">Email Login *</label>
                <div className="lp-input-wrapper">
                  <span className="lp-input-icon">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <rect x="2" y="4" width="20" height="16" rx="2"/>
                      <polyline points="2,4 12,13 22,4"/>
                    </svg>
                  </span>
                  <input
                    className="lp-input"
                    type="email"
                    placeholder="Masukkan email aktif Anda"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    autoComplete="username"
                    required
                  />
                </div>
              </div>

              <div className="lp-field-group">
                <label className="lp-label">Kata Sandi *</label>
                <div className="lp-input-wrapper">
                  <span className="lp-input-icon">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
                      <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
                    </svg>
                  </span>
                  <input
                    className="lp-input"
                    type={showPassword ? "text" : "password"}
                    placeholder="Minimal 6 karakter"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    autoComplete="new-password"
                    required
                  />
                  <button
                    type="button"
                    className="lp-eye-btn"
                    onClick={() => setShowPassword(!showPassword)}
                    tabIndex={-1}
                  >
                    {showPassword ? (
                      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"/>
                        <path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"/>
                        <line x1="1" y1="1" x2="23" y2="23"/>
                      </svg>
                    ) : (
                      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                        <circle cx="12" cy="12" r="3"/>
                      </svg>
                    )}
                  </button>
                </div>
              </div>

              <div className="lp-field-group">
                <label className="lp-label">Konfirmasi Kata Sandi *</label>
                <div className="lp-input-wrapper">
                  <span className="lp-input-icon">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                    </svg>
                  </span>
                  <input
                    className="lp-input"
                    type={showPassword ? "text" : "password"}
                    placeholder="Ulangi kata sandi"
                    value={confirmPassword}
                    onChange={(e) => setConfirmPassword(e.target.value)}
                    autoComplete="new-password"
                    required
                  />
                </div>
              </div>

              <button
                type="submit"
                className="lp-submit-btn"
                disabled={isLoading}
                style={{ marginTop: "8px" }}
              >
                {isLoading ? <span className="lp-spinner" /> : "🚀 Buat Akun Admin & Mulai Sistem"}
              </button>
            </form>
          )}
        </div>
      </div>
    </div>
  );
}
