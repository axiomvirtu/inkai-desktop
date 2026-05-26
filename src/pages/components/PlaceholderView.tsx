import React from "react";
import SidebarIcon from "./SidebarIcon";

interface PlaceholderViewProps {
  activeMenu: "pengaturan" | "manajemenUser" | string;
}

export const PlaceholderView: React.FC<PlaceholderViewProps> = ({ activeMenu }) => {
  const isSettings = activeMenu === "pengaturan";

  return (
    <div className="dp-placeholder-view" style={{ display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "center", minHeight: "300px", textAlign: "center", padding: "40px" }}>
      <div
        className="dp-placeholder-icon"
        style={{
          fontSize: "48px",
          color: "#9B1B1B",
          backgroundColor: "#FFF0F0",
          width: "80px",
          height: "80px",
          borderRadius: "50%",
          display: "flex",
          alignItems: "center",
          justifyContent: "center",
          marginBottom: "20px",
        }}
      >
        <SidebarIcon name={activeMenu} />
      </div>
      <h2 className="dp-placeholder-title" style={{ fontSize: "18px", fontWeight: "700", margin: "0 0 8px 0", color: "#2D3436" }}>
        {isSettings ? "Pengaturan Sistem" : "Manajemen Akun Pengguna"}
      </h2>
      <p className="dp-placeholder-text" style={{ margin: 0, fontSize: "13px", color: "#636E72", maxWidth: "420px", lineHeight: "1.6" }}>
        {isSettings
          ? "Kelola parameter operasional, webhook notifikasi OneSignal, serta masa jabatan kepengurusan di sini."
          : "Kelola hak akses untuk Administrator, Pelatih Dojo, Pengurus Cabang, serta akun Portal Orang Tua."}
      </p>
    </div>
  );
};

export default PlaceholderView;
