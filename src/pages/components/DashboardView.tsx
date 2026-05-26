import React from "react";
import type { AthleteModel, DojoModel, CoachModel, ScheduleModel, PaymentModel, NotificationModel } from "../types";
import Icon from "./Icon";

interface DashboardViewProps {
  userName: string;
  userPosition: string;
  currentDate: string;
  athletes: AthleteModel[];
  dojos: DojoModel[];
  coaches: CoachModel[];
  schedules: ScheduleModel[];
  payments: PaymentModel[];
  notifications: NotificationModel[];
  pengurusCount: number;
  setActiveMenu: (menu: string) => void;
  openAthleteAdd: () => void;
  openDojoAdd: () => void;
  triggerNotification: (msg: string) => void;
  openAbsensi: (sch: ScheduleModel, e: React.MouseEvent) => void;
}

export const DashboardView: React.FC<DashboardViewProps> = ({
  userName,
  userPosition,
  currentDate,
  athletes,
  dojos,
  coaches,
  schedules,
  payments,
  notifications,
  pengurusCount,
  setActiveMenu,
  openAthleteAdd,
  openDojoAdd,
  triggerNotification,
  openAbsensi,
}) => {
  const monthNames = [
    "Januari", "Februari", "Maret", "April", "Mei", "Juni",
    "Juli", "Agustus", "September", "Oktober", "November", "Desember"
  ];

  // Helper parsing rupiah format ke angka
  const parseRupiah = (val: string): number => {
    if (!val) return 0;
    const num = val.replace(/[^0-9]/g, "");
    return parseInt(num, 10) || 0;
  };

  // Kalkulasi Keuangan
  const paidPayments = payments.filter((p) => p.status === "Lunas");
  const pendingPayments = payments.filter((p) => p.status === "Pending");
  const unpaidPayments = payments.filter((p) => p.status === "Belum Bayar");

  const sumPaid = paidPayments.reduce((acc, p) => acc + parseRupiah(p.jumlah), 0);
  const sumPending = pendingPayments.reduce((acc, p) => acc + parseRupiah(p.jumlah), 0);
  const sumUnpaid = unpaidPayments.reduce((acc, p) => acc + parseRupiah(p.jumlah), 0);
  const totalAmount = sumPaid + sumPending + sumUnpaid;

  const lunasPercent = totalAmount > 0 ? Math.round((sumPaid / totalAmount) * 100) : 0;

  const formatRupiah = (num: number) => {
    return new Intl.NumberFormat("id-ID", {
      style: "currency",
      currency: "IDR",
      maximumFractionDigits: 0,
    }).format(num);
  };

  return (
    <div className="dp-dashboard-view">
      {/* Welcome Banner */}
      <div className="dp-welcome-row">
        <div className="dp-welcome-text">
          <h1 className="dp-view-title">Dashboard</h1>
          <p className="dp-view-subtitle">
            Selamat datang kembali, <strong>{userName}</strong> (<i>{userPosition}</i>) 👋
          </p>
        </div>
        <div className="dp-date-card">
          <Icon name="jadwal" size={18} />
          <span>{currentDate}</span>
        </div>
      </div>

      {/* Stats Card Grid */}
      <div className="dp-stats-grid">
        <div className="dp-stat-card border-red" onClick={() => setActiveMenu("atlet")} style={{ cursor: "pointer" }}>
          <div className="dp-stat-card-main">
            <div className="dp-stat-icon red-bg">
              <Icon name="atlet" size={20} />
            </div>
            <div className="dp-stat-details">
              <span className="dp-stat-label">TOTAL ATLET</span>
              <span className="dp-stat-value">{athletes.length}</span>
            </div>
          </div>
          <span className="dp-stat-desc">Data terdaftar resmi</span>
        </div>

        <div className="dp-stat-card border-blue" onClick={() => setActiveMenu("dojo")} style={{ cursor: "pointer" }}>
          <div className="dp-stat-card-main">
            <div className="dp-stat-icon blue-bg">
              <Icon name="dojo" size={20} />
            </div>
            <div className="dp-stat-details">
              <span className="dp-stat-label">TOTAL DOJO</span>
              <span className="dp-stat-value">{dojos.length}</span>
            </div>
          </div>
          <span className="dp-stat-desc">Dojo aktif tersebar</span>
        </div>

        <div className="dp-stat-card border-green" onClick={() => setActiveMenu("pelatih")} style={{ cursor: "pointer" }}>
          <div className="dp-stat-card-main">
            <div className="dp-stat-icon green-bg">
              <Icon name="pelatih" size={20} />
            </div>
            <div className="dp-stat-details">
              <span className="dp-stat-label">PELATIH</span>
              <span className="dp-stat-value">{coaches.length}</span>
            </div>
          </div>
          <span className="dp-stat-desc">Instruktur bersertifikat</span>
        </div>

        <div className="dp-stat-card border-orange" onClick={() => setActiveMenu("pengurus")} style={{ cursor: "pointer" }}>
          <div className="dp-stat-card-main">
            <div className="dp-stat-icon orange-bg">
              <Icon name="pengurus" size={20} />
            </div>
            <div className="dp-stat-details">
              <span className="dp-stat-label">PENGURUS</span>
              <span className="dp-stat-value">{pengurusCount}</span>
            </div>
          </div>
          <span className="dp-stat-desc">Pengurus aktif kab.</span>
        </div>

        <div className="dp-stat-card border-purple" onClick={() => setActiveMenu("iuranPembayaran")} style={{ cursor: "pointer" }}>
          <div className="dp-stat-card-main">
            <div className="dp-stat-icon purple-bg">
              <Icon name="iuran" size={20} />
            </div>
            <div className="dp-stat-details">
              <span className="dp-stat-label">IURAN LUNAS</span>
              <span className="dp-stat-value" style={{ fontSize: "18px" }}>{formatRupiah(sumPaid)}</span>
            </div>
          </div>
          <span className="dp-stat-desc">Dana iuran terkumpul</span>
        </div>

        <div className="dp-stat-card border-teal" onClick={() => setActiveMenu("iuranPembayaran")} style={{ cursor: "pointer" }}>
          <div className="dp-stat-card-main">
            <div className="dp-stat-icon teal-bg">
              <Icon name="tagihan" size={20} />
            </div>
            <div className="dp-stat-details">
              <span className="dp-stat-label">TAGIHAN PENDING</span>
              <span className="dp-stat-value">{pendingPayments.length}</span>
            </div>
          </div>
          <span className="dp-stat-desc">Menunggu verifikasi</span>
        </div>
      </div>

      {/* Grid split Quick Actions + Schedule / Announcements + Finance Summary */}
      <div className="dp-grid-row">
        <div className="dp-grid-col flex-3">
          <section className="dp-card">
            <h3 className="dp-card-title">Aksi Cepat</h3>
            <div className="dp-quick-actions-grid">
              <button className="dp-qa-item" onClick={openAthleteAdd}>
                <div className="dp-qa-icon red-bg-light">
                  <Icon name="atlet" size={20} className="red-text" />
                </div>
                <span className="dp-qa-label">Tambah Atlet</span>
              </button>

              <button className="dp-qa-item" onClick={openDojoAdd}>
                <div className="dp-qa-icon blue-bg-light">
                  <Icon name="dojo" size={20} className="blue-text" />
                </div>
                <span className="dp-qa-label">Tambah Dojo</span>
              </button>

              <button className="dp-qa-item" onClick={() => setActiveMenu("ujianSabuk")}>
                <div className="dp-qa-icon green-bg-light">
                  <Icon name="ujian" size={20} className="green-text" />
                </div>
                <span className="dp-qa-label">Jadwalkan Ujian</span>
              </button>

              <button className="dp-qa-item" onClick={() => triggerNotification("Pengumuman push notification terkirim ke semua HP Anggota!")}>
                <div className="dp-qa-icon orange-bg-light">
                  <Icon name="notifikasi" size={20} className="orange-text" />
                </div>
                <span className="dp-qa-label">Buat Pengumuman</span>
              </button>

              <button className="dp-qa-item" onClick={() => setActiveMenu("iuranPembayaran")}>
                <div className="dp-qa-icon purple-bg-light">
                  <Icon name="iuran" size={20} className="purple-text" />
                </div>
                <span className="dp-qa-label">Catat Pembayaran</span>
              </button>

              <button className="dp-qa-item" onClick={() => setActiveMenu("laporan")}>
                <div className="dp-qa-icon teal-bg-light">
                  <Icon name="laporan" size={20} className="teal-text" />
                </div>
                <span className="dp-qa-label">Laporan Bulanan</span>
              </button>
            </div>
          </section>

          {/* Near Schedule Panel */}
          <section className="dp-card margin-top-24">
            <div className="dp-card-header-row">
              <h3 className="dp-card-title">Jadwal Terdekat</h3>
              <button className="dp-card-action" onClick={() => setActiveMenu("jadwalAbsensi")}>Lihat Semua</button>
            </div>
            <div className="dp-schedule-list">
              {schedules.slice(0, 2).map((sch) => (
                <div key={sch.id} className="dp-schedule-item">
                  <div className="dp-schedule-date">
                    <span className="dp-sched-day">{sch.date.split("-")[2]}</span>
                    <span className="dp-sched-month">
                      {monthNames[new Date(sch.date).getMonth()].slice(0, 3)}
                    </span>
                  </div>
                  <div className="dp-schedule-info">
                    <h4 className="dp-sched-title">{sch.title}</h4>
                    <p className="dp-sched-meta">
                      <span>🕒 {sch.jam}</span>
                      <span className="dp-bullet">•</span>
                      <span>📍 {sch.dojo}</span>
                    </p>
                  </div>
                  <button className="dp-sched-btn" onClick={(e) => openAbsensi(sch, e)}>Absen</button>
                </div>
              ))}
            </div>
          </section>
        </div>

        <div className="dp-grid-col flex-2">
          <section className="dp-card">
            <div className="dp-card-header-row">
              <h3 className="dp-card-title">Pengumuman Terbaru</h3>
              <button className="dp-card-action" onClick={() => triggerNotification("Tidak ada pengumuman lama.")}>Lihat Semua</button>
            </div>
            <div className="dp-announcements-list">
              {notifications && notifications.length > 0 ? (
                notifications.slice(0, 3).map((notif) => (
                  <div key={notif.id} className="dp-announcement-item">
                    <div className="dp-ann-icon orange-bg-light">
                      <Icon name="notifikasi" size={18} className="orange-text" />
                    </div>
                    <div className="dp-ann-content">
                      <h4 className="dp-ann-title">Pengumuman Push</h4>
                      <p className="dp-ann-body">{notif.message}</p>
                      <span className="dp-ann-time">{notif.timestamp}</span>
                    </div>
                  </div>
                ))
              ) : (
                <div style={{ textAlign: "center", padding: "30px 20px", color: "#9CA3AF" }}>
                  <Icon name="notifikasi" size={24} style={{ display: "inline-block", marginBottom: "8px", opacity: 0.5 }} />
                  <p style={{ margin: 0, fontSize: "14px" }}>Belum ada pengumuman terbaru.</p>
                </div>
              )}
            </div>
          </section>

          <section className="dp-card margin-top-24">
            <h3 className="dp-card-title">Ringkasan Keuangan Iuran</h3>
            <div className="dp-chart-block">
              <div className="dp-doughnut-chart">
                <div className="dp-doughnut-ring" style={{
                  background: `conic-gradient(#228B22 0% ${lunasPercent}%, rgba(255,255,255,0.08) ${lunasPercent}% 100%)`
                }}>
                  <div className="dp-doughnut-center">
                    <span className="dp-doughnut-percent">{lunasPercent}%</span>
                    <span className="dp-doughnut-desc">Lunas</span>
                  </div>
                </div>
              </div>
              <div className="dp-chart-legends">
                <div className="dp-legend-item">
                  <span className="dp-legend-dot green-dot"></span>
                  <span className="dp-legend-label">Lunas</span>
                  <span className="dp-legend-value">{formatRupiah(sumPaid)}</span>
                </div>
                <div className="dp-legend-item">
                  <span className="dp-legend-dot orange-dot"></span>
                  <span className="dp-legend-label">Pending</span>
                  <span className="dp-legend-value">{formatRupiah(sumPending)}</span>
                </div>
                <div className="dp-legend-item">
                  <span className="dp-legend-dot red-dot"></span>
                  <span className="dp-legend-label">Belum Bayar</span>
                  <span className="dp-legend-value">{formatRupiah(sumUnpaid)}</span>
                </div>
              </div>
            </div>
          </section>
        </div>
      </div>
    </div>
  );
};

export default DashboardView;
