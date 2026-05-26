import { useState } from "react";
import bgImage from "../assets/bg.png";
import logoImage from "../assets/Logo.png";
import "./LoginPage.css";

interface LoginPageProps {
  onLogin?: (email: string, password: string) => Promise<boolean>;
  onForgotPassword?: (email: string) => Promise<void>;
  onSetupAdmin?: () => void;
  onRegister?: () => void;
  authError?: string | null;
}

function ShieldIcon() {
  return (
    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
    </svg>
  );
}

function RefreshIcon() {
  return (
    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="23 4 23 10 17 10"/>
      <polyline points="1 20 1 14 7 14"/>
      <path d="M3.51 9a9 9 0 0 1 14.85-3.36L23 10M1 14l4.64 4.36A9 9 0 0 0 20.49 15"/>
    </svg>
  );
}

function BarChartIcon() {
  return (
    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <line x1="18" y1="20" x2="18" y2="10"/>
      <line x1="12" y1="20" x2="12" y2="4"/>
      <line x1="6" y1="20" x2="6" y2="14"/>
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

function LockIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <rect x="3" y="11" width="18" height="11" rx="2" ry="2"/>
      <path d="M7 11V7a5 5 0 0 1 10 0v4"/>
    </svg>
  );
}

function EyeIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
      <circle cx="12" cy="12" r="3"/>
    </svg>
  );
}

function EyeOffIcon() {
  return (
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"/>
      <path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"/>
      <line x1="1" y1="1" x2="23" y2="23"/>
    </svg>
  );
}

function FeatureItem({ icon, title, subtitle }: { icon: React.ReactNode; title: string; subtitle: string }) {
  return (
    <div className="lp-feature-item">
      <div className="lp-feature-icon">{icon}</div>
      <div className="lp-feature-title">{title}</div>
      <div className="lp-feature-subtitle">{subtitle}</div>
    </div>
  );
}

export default function LoginPage({ onLogin, onForgotPassword, onSetupAdmin, onRegister, authError }: LoginPageProps) {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState("");
  const [message, setMessage] = useState("");

  async function handleLogin(e: React.FormEvent) {
    e.preventDefault();
    if (!email || !password) {
      setError("Email/NIA dan kata sandi tidak boleh kosong.");
      return;
    }
    setError("");
    setMessage("");
    setIsLoading(true);
    try {
      if (onLogin) {
        const success = await onLogin(email, password);
        if (!success) setError("Email/NIA atau kata sandi salah. Pastikan akun terdaftar di Firebase.");
      }
    } finally {
      setIsLoading(false);
    }
  }

  async function handleForgot() {
    if (!email) {
      setError("Silakan masukkan email Anda di kolom email terlebih dahulu untuk mereset kata sandi.");
      return;
    }
    setError("");
    setMessage("");
    setIsLoading(true);
    try {
      if (onForgotPassword) {
        await onForgotPassword(email);
        setMessage("Tautan reset kata sandi telah dikirim ke email Anda!");
      }
    } catch (err: any) {
      setError(err.message || "Gagal mengirim tautan reset.");
    } finally {
      setIsLoading(false);
    }
  }

  return (
    <div className="lp-root">
      {/* Left Banner */}
      <div
        className="lp-banner"
        style={{ backgroundImage: `url(${bgImage})` }}
      >
        <div className="lp-banner-overlay" />
        <div className="lp-banner-content">
          {/* Logo & App Name */}
          <div className="lp-banner-header">
            <div className="lp-logo-circle">
              <img src={logoImage} alt="INKAI Logo" className="lp-logo-img" />
            </div>
            <div className="lp-app-name">
              <span className="lp-app-name-main">INKAI KABUPATEN</span>
              <span className="lp-app-name-sub">PASURUAN</span>
            </div>
          </div>

          {/* Spacer */}
          <div className="lp-banner-spacer" />

          {/* Feature Items */}
          <div className="lp-features">
            <FeatureItem icon={<ShieldIcon />} title="Data Aman" subtitle="Keamanan data terjamin" />
            <FeatureItem icon={<RefreshIcon />} title="Terintegrasi" subtitle="Semua informasi dalam satu sistem" />
            <FeatureItem icon={<BarChartIcon />} title="Laporan Lengkap" subtitle="Pantau perkembangan dengan mudah" />
          </div>
        </div>
      </div>

      {/* Right Form */}
      <div className="lp-form-panel">
        <div className="lp-form-container">
          <form onSubmit={handleLogin} className="lp-form">
            <h1 className="lp-form-title">Selamat Datang Kembali!</h1>
            <p className="lp-form-subtitle">Masuk untuk melanjutkan ke akun Anda</p>

            {(error || authError) && <div className="lp-error-banner">{error || authError}</div>}
            {message && <div className="lp-error-banner" style={{ backgroundColor: "#e3fcec", color: "#00b341", border: "1px solid #c3f2d6" }}>{message}</div>}

            <div className="lp-field-group">
              <label className="lp-label" htmlFor="email-input">Email atau NIA</label>
              <div className="lp-input-wrapper">
                <span className="lp-input-icon"><MailIcon /></span>
                <input
                  id="email-input"
                  className="lp-input"
                  type="text"
                  placeholder="Masukkan email atau NIA"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  autoComplete="username"
                />
              </div>
            </div>

            <div className="lp-field-group">
              <label className="lp-label" htmlFor="password-input">Kata Sandi</label>
              <div className="lp-input-wrapper">
                <span className="lp-input-icon"><LockIcon /></span>
                <input
                  id="password-input"
                  className="lp-input"
                  type={showPassword ? "text" : "password"}
                  placeholder="Masukkan kata sandi"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  autoComplete="current-password"
                />
                <button
                  type="button"
                  className="lp-eye-btn"
                  onClick={() => setShowPassword(!showPassword)}
                  tabIndex={-1}
                  aria-label={showPassword ? "Sembunyikan kata sandi" : "Tampilkan kata sandi"}
                >
                  {showPassword ? <EyeOffIcon /> : <EyeIcon />}
                </button>
              </div>
            </div>

            <div className="lp-forgot-row">
              <button type="button" className="lp-forgot-btn" onClick={handleForgot} disabled={isLoading}>Lupa kata sandi?</button>
            </div>

            <button
              id="login-btn"
              type="submit"
              className="lp-submit-btn"
              disabled={isLoading}
            >
              {isLoading ? (
                <span className="lp-spinner" />
              ) : (
                "Masuk"
              )}
            </button>

          </form>

          {/* Tautan Daftar */}
          <div style={{ marginTop: "20px", textAlign: "center" }}>
            <span className="lp-register-text">Belum punya akun? </span>
            <button
              type="button"
              className="lp-register-btn"
              onClick={() => onRegister?.()}
            >
              Daftar sekarang
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
