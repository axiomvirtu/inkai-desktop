import React, { useState } from "react";
import type { AthleteModel, DojoModel } from "../types";

interface AtletViewProps {
  athletes: AthleteModel[];
  dojos: DojoModel[];
  onAdd: () => void;
  onEdit: (athlete: AthleteModel) => void;
  onDelete: (id: string) => void;
  triggerNotification: (msg: string) => void;
}

export const AtletView: React.FC<AtletViewProps> = ({
  athletes,
  dojos,
  onAdd,
  onEdit,
  onDelete,
  triggerNotification,
}) => {
  const [searchQuery, setSearchQuery] = useState("");
  const [filterDojo, setFilterDojo] = useState("Semua");
  const [selectedAthleteId, setSelectedAthleteId] = useState<string>("1");
  const [activeTab, setActiveTab] = useState<"biodata" | "orangtua" | "medis">("biodata");

  // Filtering
  const filteredAthletes = athletes.filter((ath) => {
    const matchesSearch = ath.name.toLowerCase().includes(searchQuery.toLowerCase());
    const matchesDojo = filterDojo === "Semua" || ath.dojo === filterDojo;
    return matchesSearch && matchesDojo;
  });

  const selectedAthlete = athletes.find((a) => a.id === selectedAthleteId) || athletes[0];

  return (
    <div className="dp-feature-view" style={{ animation: "fadeIn 0.3s ease-out" }}>
      <div className="dp-view-header" style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "24px" }}>
        <div>
          <h1 className="dp-view-title" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436", margin: "0 0 4px 0" }}>Manajemen Data Atlet</h1>
          <p className="dp-view-subtitle" style={{ fontSize: "13px", color: "#636E72", margin: 0 }}>Kelola informasi biodata, dojo, sabuk, dan berkas medis atlet.</p>
        </div>
        <button 
          onClick={onAdd}
          className="dp-primary-btn" 
          style={{ 
            display: "flex", alignItems: "center", gap: "8px", 
            padding: "10px 20px", fontSize: "14px", fontWeight: "600",
            backgroundColor: "#E53E3E", color: "#fff", border: "none", borderRadius: "8px",
            boxShadow: "0 4px 14px rgba(229, 62, 62, 0.3)", cursor: "pointer", transition: "all 0.2s"
          }}
          onMouseOver={(e) => e.currentTarget.style.transform = "translateY(-2px)"}
          onMouseOut={(e) => e.currentTarget.style.transform = "translateY(0)"}
        >
          <span style={{ fontSize: "18px" }}>+</span> Tambah Atlet
        </button>
      </div>

      {/* Mini Stats Row */}
      <div className="dp-stats-mini-row" style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(200px, 1fr))", gap: "16px", marginBottom: "24px" }}>
        <div className="dp-stat-mini-card" style={{ backgroundColor: "#fff", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", boxShadow: "0 2px 8px rgba(0,0,0,0.02)", display: "flex", flexDirection: "column", gap: "4px" }}>
          <span className="dp-sm-label" style={{ fontSize: "11px", fontWeight: "700", color: "#6B7280", letterSpacing: "0.5px" }}>👥 TOTAL ATLET</span>
          <span className="dp-sm-value" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436" }}>{athletes.length}</span>
        </div>
        <div className="dp-stat-mini-card" style={{ backgroundColor: "#fff", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", boxShadow: "0 2px 8px rgba(0,0,0,0.02)", display: "flex", flexDirection: "column", gap: "4px" }}>
          <span className="dp-sm-label" style={{ fontSize: "11px", fontWeight: "700", color: "#8B4513", letterSpacing: "0.5px" }}>🟫 SABUK COKLAT (KYU 3-1)</span>
          <span className="dp-sm-value" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436" }}>
            {athletes.filter((a) => a.sabuk === "Coklat").length}
          </span>
        </div>
        <div className="dp-stat-mini-card" style={{ backgroundColor: "#fff", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", boxShadow: "0 2px 8px rgba(0,0,0,0.02)", display: "flex", flexDirection: "column", gap: "4px" }}>
          <span className="dp-sm-label" style={{ fontSize: "11px", fontWeight: "700", color: "#000", letterSpacing: "0.5px" }}>⬛ SABUK HITAM (DAN)</span>
          <span className="dp-sm-value" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436" }}>
            {athletes.filter((a) => a.sabuk === "Hitam").length}
          </span>
        </div>
        <div className="dp-stat-mini-card" style={{ backgroundColor: "#fff", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", boxShadow: "0 2px 8px rgba(0,0,0,0.02)", display: "flex", flexDirection: "column", gap: "4px" }}>
          <span className="dp-sm-label" style={{ fontSize: "11px", fontWeight: "700", color: "#10B981", letterSpacing: "0.5px" }}>⚡ AKTIF LATIHAN</span>
          <span className="dp-sm-value" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436" }}>
            {athletes.filter((a) => a.status === "Aktif").length}
          </span>
        </div>
      </div>

      {/* Filter Bar */}
      <div className="dp-filters-bar" style={{ display: "flex", gap: "12px", marginBottom: "20px" }}>
        <div className="dp-search-wrapper" style={{ flex: 1, position: "relative", display: "flex", alignItems: "center" }}>
          <svg style={{ position: "absolute", left: "12px", color: "#9CA3AF" }} width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <circle cx="11" cy="11" r="8" />
            <line x1="21" y1="21" x2="16.65" y2="16.65" />
          </svg>
          <input
            type="text"
            placeholder="Cari atlet berdasarkan nama..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            style={{ width: "100%", padding: "10px 10px 10px 36px", border: "1px solid #D1D5DB", borderRadius: "8px", fontSize: "13px", outline: "none" }}
          />
        </div>
        <select value={filterDojo} onChange={(e) => setFilterDojo(e.target.value)} style={{ padding: "10px 16px", border: "1px solid #D1D5DB", borderRadius: "8px", fontSize: "13px", outline: "none", backgroundColor: "#fff", cursor: "pointer", minWidth: "180px" }}>
          <option value="Semua">Semua Dojo</option>
          {dojos.map((d) => (
            <option key={d.id} value={d.name}>
              {d.name}
            </option>
          ))}
        </select>
      </div>

      {/* Split Layout: Table on left, Details on right */}
      <div className="dp-grid-row" style={{ display: "grid", gridTemplateColumns: "1.3fr 0.7fr", gap: "24px", alignItems: "start" }}>
        
        {/* Kiri: Tabel Atlet */}
        <div className="dp-grid-col flex-3" style={{ backgroundColor: "#fff", borderRadius: "16px", border: "1px solid #E5E7EB", boxShadow: "0 4px 20px rgba(0,0,0,0.03)", overflow: "hidden" }}>
          <div className="dp-table-container" style={{ overflowX: "auto", maxHeight: "600px" }}>
            <table className="dp-data-table" style={{ width: "100%", borderCollapse: "collapse", textAlign: "left", fontSize: "13px" }}>
              <thead style={{ position: "sticky", top: 0, backgroundColor: "#F9FAFB", borderBottom: "1px solid #E5E7EB", zIndex: 1 }}>
                <tr>
                  <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Nama Atlet</th>
                  <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Dojo Asal</th>
                  <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Sabuk</th>
                  <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Status</th>
                  <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563", textAlign: "right" }}>Aksi</th>
                </tr>
              </thead>
              <tbody>
                {filteredAthletes.map((ath) => (
                  <tr
                    key={ath.id}
                    onClick={() => setSelectedAthleteId(ath.id)}
                    style={{
                      backgroundColor: selectedAthleteId === ath.id ? "#FEF2F2" : "#fff",
                      borderBottom: "1px solid #F3F4F6",
                      cursor: "pointer",
                      transition: "background-color 0.2s"
                    }}
                    onMouseOver={(e) => { if (selectedAthleteId !== ath.id) e.currentTarget.style.backgroundColor = "#F9FAFB" }}
                    onMouseOut={(e) => { if (selectedAthleteId !== ath.id) e.currentTarget.style.backgroundColor = "#fff" }}
                  >
                    <td style={{ padding: "14px 16px" }}>
                      <div style={{ display: "flex", alignItems: "center", gap: "10px" }}>
                        <div style={{ width: "32px", height: "32px", borderRadius: "50%", backgroundColor: "#E5E7EB", display: "flex", alignItems: "center", justifyContent: "center", fontSize: "14px" }}>
                          {ath.avatarUrl}
                        </div>
                        <div>
                          <div style={{ fontWeight: "600", color: selectedAthleteId === ath.id ? "#B91C1C" : "#2D3436" }}>{ath.name}</div>
                          <div style={{ fontSize: "11px", color: "#6B7280" }}>Masuk: {ath.tglMasuk}</div>
                        </div>
                      </div>
                    </td>
                    <td style={{ padding: "14px 16px", color: "#636E72", fontWeight: 500 }}>{ath.dojo}</td>
                    <td style={{ padding: "14px 16px" }}>
                      <span
                        className="dp-badge"
                        style={{
                          backgroundColor: ath.sabukColor,
                          color: ["Putih", "Kuning"].includes(ath.sabuk) ? "#000" : "#fff",
                          border: ath.sabuk === "Putih" ? "1px solid #ccc" : "none",
                          padding: "4px 8px", borderRadius: "100px", fontSize: "11px", fontWeight: "600",
                          boxShadow: "0 2px 4px rgba(0,0,0,0.1)"
                        }}
                      >
                        {ath.sabuk}
                      </span>
                    </td>
                    <td style={{ padding: "14px 16px" }}>
                      <span style={{ display: "inline-flex", alignItems: "center", gap: "6px", fontSize: "12px", fontWeight: "500", color: ath.status === "Aktif" ? "#10B981" : "#EF4444" }}>
                        <span style={{ display: "block", width: "8px", height: "8px", borderRadius: "50%", backgroundColor: ath.status === "Aktif" ? "#10B981" : "#EF4444" }}></span>
                        {ath.status}
                      </span>
                    </td>
                    <td style={{ padding: "14px 16px", textAlign: "right" }}>
                      <div style={{ display: "flex", justifyContent: "flex-end", gap: "8px" }}>
                        <button
                          onClick={(e) => { e.stopPropagation(); onEdit(ath); }}
                          style={{ padding: "6px 12px", backgroundColor: "#fff", border: "1px solid #D1D5DB", borderRadius: "6px", fontSize: "12px", fontWeight: "600", color: "#4B5563", cursor: "pointer", transition: "all 0.2s" }}
                          onMouseOver={(e) => { e.currentTarget.style.backgroundColor = "#F9FAFB"; e.currentTarget.style.color = "#111827" }}
                          onMouseOut={(e) => { e.currentTarget.style.backgroundColor = "#fff"; e.currentTarget.style.color = "#4B5563" }}
                        >Edit</button>
                        <button
                          onClick={(e) => { e.stopPropagation(); onDelete(ath.id); }}
                          style={{ padding: "6px 12px", backgroundColor: "#FEF2F2", border: "1px solid #FCA5A5", borderRadius: "6px", fontSize: "12px", fontWeight: "600", color: "#DC2626", cursor: "pointer", transition: "all 0.2s" }}
                          onMouseOver={(e) => { e.currentTarget.style.backgroundColor = "#FEE2E2"; }}
                          onMouseOut={(e) => { e.currentTarget.style.backgroundColor = "#FEF2F2"; }}
                        >Hapus</button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
            {filteredAthletes.length === 0 && (
              <div style={{ padding: "40px", textAlign: "center", color: "#9CA3AF", fontSize: "13px" }}>
                Tidak ada data atlet ditemukan.
              </div>
            )}
          </div>
        </div>

        {/* Kanan: Profil Atlet */}
        <div className="dp-grid-col flex-2">
          {selectedAthlete ? (
            <div className="dp-detail-card" style={{ backgroundColor: "#fff", borderRadius: "16px", border: "1px solid #E5E7EB", boxShadow: "0 4px 20px rgba(0,0,0,0.03)", padding: "24px", position: "sticky", top: "24px" }}>
              <div className="dp-detail-header" style={{ display: "flex", alignItems: "center", gap: "16px", marginBottom: "20px" }}>
                <div className="dp-detail-avatar lg" style={{ width: "64px", height: "64px", borderRadius: "50%", backgroundColor: "#F3F4F6", display: "flex", alignItems: "center", justifyContent: "center", fontSize: "28px" }}>
                  {selectedAthlete.avatarUrl}
                </div>
                <div>
                  <h2 style={{ margin: "0 0 4px 0", fontSize: "18px", fontWeight: "800", color: "#111827" }}>{selectedAthlete.name}</h2>
                  <p style={{ margin: 0, fontSize: "12px", color: "#6B7280", fontWeight: "500" }}>ID Sistem: {selectedAthlete.id || "-"}</p>
                </div>
              </div>

              {/* Tabs Modern */}
              <div className="dp-detail-tabs" style={{ display: "flex", borderBottom: "1px solid #E5E7EB", marginBottom: "20px" }}>
                <button
                  className={`dp-tab-btn ${activeTab === "biodata" ? "active" : ""}`}
                  onClick={() => setActiveTab("biodata")}
                  style={{ flex: 1, padding: "10px", backgroundColor: "transparent", border: "none", borderBottom: activeTab === "biodata" ? "2px solid #E53E3E" : "2px solid transparent", color: activeTab === "biodata" ? "#E53E3E" : "#6B7280", fontWeight: "600", fontSize: "13px", cursor: "pointer", transition: "all 0.2s" }}
                >Biodata</button>
                <button
                  className={`dp-tab-btn ${activeTab === "orangtua" ? "active" : ""}`}
                  onClick={() => setActiveTab("orangtua")}
                  style={{ flex: 1, padding: "10px", backgroundColor: "transparent", border: "none", borderBottom: activeTab === "orangtua" ? "2px solid #E53E3E" : "2px solid transparent", color: activeTab === "orangtua" ? "#E53E3E" : "#6B7280", fontWeight: "600", fontSize: "13px", cursor: "pointer", transition: "all 0.2s" }}
                >Wali</button>
                <button
                  className={`dp-tab-btn ${activeTab === "medis" ? "active" : ""}`}
                  onClick={() => setActiveTab("medis")}
                  style={{ flex: 1, padding: "10px", backgroundColor: "transparent", border: "none", borderBottom: activeTab === "medis" ? "2px solid #E53E3E" : "2px solid transparent", color: activeTab === "medis" ? "#E53E3E" : "#6B7280", fontWeight: "600", fontSize: "13px", cursor: "pointer", transition: "all 0.2s" }}
                >Medis</button>
              </div>

              {/* Isi Tab */}
              <div className="dp-tab-content">
                {activeTab === "biodata" && (
                  <div className="dp-info-grid" style={{ display: "flex", flexDirection: "column", gap: "16px" }}>
                    <div className="dp-info-item">
                      <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Tempat, Tgl Lahir</span>
                      <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedAthlete.profile?.tempatTanggalLahir || "-"}</strong>
                    </div>
                    <div className="dp-info-item">
                      <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Alamat Lengkap</span>
                      <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedAthlete.profile?.alamat || "-"}</strong>
                    </div>
                    <div className="dp-info-item">
                      <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Pekerjaan / Sekolah</span>
                      <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedAthlete.profile?.sekolah || "-"}</strong>
                    </div>
                    <div className="dp-info-item" style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "12px" }}>
                      <div>
                        <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Golongan Darah</span>
                        <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedAthlete.profile?.golonganDarah || "-"}</strong>
                      </div>
                      <div>
                        <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Jenis Kelamin</span>
                        <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedAthlete.profile?.jenisKelamin || "-"}</strong>
                      </div>
                    </div>
                  </div>
                )}
                {activeTab === "orangtua" && (
                  <div className="dp-info-grid" style={{ display: "flex", flexDirection: "column", gap: "16px" }}>
                    <div className="dp-info-item">
                      <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Nama Ayah</span>
                      <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedAthlete.profile?.ayah || "-"}</strong>
                    </div>
                    <div className="dp-info-item">
                      <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Nama Ibu</span>
                      <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedAthlete.profile?.ibu || "-"}</strong>
                    </div>
                    <div className="dp-info-item">
                      <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Nomor Handphone (Ortu/Wali)</span>
                      <strong style={{ fontSize: "13px", color: "#10B981" }}>{selectedAthlete.profile?.kontakDaruratHp || "-"}</strong>
                    </div>
                  </div>
                )}
                {activeTab === "medis" && (
                  <div className="dp-info-grid" style={{ display: "flex", flexDirection: "column", gap: "16px" }}>
                    <div className="dp-info-item">
                      <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Riwayat Cedera / Penyakit</span>
                      <strong style={{ fontSize: "13px", color: "#EF4444" }}>{selectedAthlete.profile?.riwayatCedera || "Tidak ada riwayat medis serius"}</strong>
                    </div>
                  </div>
                )}
              </div>
            </div>
          ) : (
            <div style={{ backgroundColor: "#fff", borderRadius: "16px", border: "1px dashed #D1D5DB", padding: "40px", textAlign: "center", color: "#9CA3AF" }}>
              Pilih atlet pada tabel untuk melihat detailnya.
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default AtletView;
