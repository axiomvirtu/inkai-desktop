import React from "react";

interface LaporanViewProps {
  triggerNotification: (msg: string) => void;
}

export const LaporanView: React.FC<LaporanViewProps> = () => {
  return (
    <div className="dp-feature-view" style={{ animation: "fadeIn 0.4s ease-out", height: "100%", display: "flex", flexDirection: "column" }}>
      <div className="dp-view-header" style={{ marginBottom: "24px" }}>
        <div>
          <h1 className="dp-view-title" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436", margin: "0 0 4px 0" }}>
            Pusat Pelaporan
          </h1>
          <p className="dp-view-subtitle" style={{ fontSize: "13px", color: "#636E72", margin: 0 }}>
            Laporan › Input & Ekspor Data
          </p>
        </div>
      </div>

      <div style={{
        flex: 1,
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        alignItems: "center",
        backgroundColor: "#fff",
        borderRadius: "16px",
        border: "1px dashed #D1D5DB",
        padding: "40px 20px",
        textAlign: "center"
      }}>
        <div style={{ fontSize: "64px", marginBottom: "16px", animation: "bounce 2s infinite" }}>
          🚀
        </div>
        <h2 style={{ margin: "0 0 12px 0", fontSize: "22px", fontWeight: "700", color: "#2D3436" }}>
          Segera Hadir (Coming Soon)
        </h2>
        <p style={{ maxWidth: "450px", margin: "0 auto", fontSize: "14px", color: "#636E72", lineHeight: "1.6" }}>
          Modul ini dirancang khusus untuk memungkinkan Anda menginput, membuat, dan mencetak laporan resmi (seperti Rekap Atlet & Keuangan) dengan mudah. Fitur ini sedang dalam tahap penyempurnaan akhir dan akan segera tersedia pada versi mendatang!
        </p>
        <div style={{ marginTop: "32px", padding: "12px 24px", backgroundColor: "#F3F4F6", borderRadius: "100px", fontSize: "12px", color: "#4B5563", fontWeight: "600" }}>
          Pantau terus pembaruan aplikasi Anda melalui menu Pengaturan
        </div>
      </div>
    </div>
  );
};

export default LaporanView;
