import React from "react";
import type { CoachModel, DojoModel } from "../types";

interface PelatihViewProps {
  coaches: CoachModel[];
  dojos: DojoModel[];
  onAdd: () => void;
  onEdit: (coach: CoachModel) => void;
  onDelete: (id: string) => void;
}

export const PelatihView: React.FC<PelatihViewProps> = ({ coaches, dojos, onAdd, onEdit, onDelete }) => {
  return (
    <div className="dp-feature-view" style={{ animation: "fadeIn 0.3s ease-out" }}>
      <div className="dp-view-header" style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "24px" }}>
        <div>
          <h1 className="dp-view-title" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436", margin: "0 0 4px 0" }}>Roster Pelatih Cabang</h1>
          <p className="dp-view-subtitle" style={{ fontSize: "13px", color: "#636E72", margin: 0 }}>Instruktur dan Dewan Guru resmi INKAI Kabupaten Pasuruan.</p>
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
          <span style={{ fontSize: "18px" }}>+</span> Tambah Pelatih
        </button>
      </div>

      {/* Stats Mini Row */}
      <div className="dp-stats-mini-row" style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(200px, 1fr))", gap: "16px", marginBottom: "24px" }}>
        <div className="dp-stat-mini-card" style={{ backgroundColor: "#fff", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", boxShadow: "0 2px 8px rgba(0,0,0,0.02)", display: "flex", flexDirection: "column", gap: "4px" }}>
          <span className="dp-sm-label" style={{ fontSize: "11px", fontWeight: "700", color: "#6B7280", letterSpacing: "0.5px" }}>🧑‍🏫 TOTAL PELATIH</span>
          <span className="dp-sm-value" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436" }}>{coaches.length}</span>
        </div>
        <div className="dp-stat-mini-card" style={{ backgroundColor: "#fff", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", boxShadow: "0 2px 8px rgba(0,0,0,0.02)", display: "flex", flexDirection: "column", gap: "4px" }}>
          <span className="dp-sm-label" style={{ fontSize: "11px", fontWeight: "700", color: "#10B981", letterSpacing: "0.5px" }}>✅ PELATIH AKTIF</span>
          <span className="dp-sm-value" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436" }}>
            {coaches.filter((c) => c.status === "Aktif").length}
          </span>
        </div>
        <div className="dp-stat-mini-card" style={{ backgroundColor: "#fff", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", boxShadow: "0 2px 8px rgba(0,0,0,0.02)", display: "flex", flexDirection: "column", gap: "4px" }}>
          <span className="dp-sm-label" style={{ fontSize: "11px", fontWeight: "700", color: "#8B4513", letterSpacing: "0.5px" }}>🥋 DEWAN GURU (DAN)</span>
          <span className="dp-sm-value" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436" }}>
            {coaches.filter((c) => c.sabuk.toLowerCase().includes("dan")).length}
          </span>
        </div>
      </div>

      <div style={{ backgroundColor: "#fff", borderRadius: "16px", border: "1px solid #E5E7EB", boxShadow: "0 4px 20px rgba(0,0,0,0.03)", overflow: "hidden" }}>
        <div className="dp-table-container" style={{ overflowX: "auto" }}>
          <table className="dp-data-table" style={{ width: "100%", borderCollapse: "collapse", textAlign: "left", fontSize: "13px" }}>
            <thead style={{ position: "sticky", top: 0, backgroundColor: "#F9FAFB", borderBottom: "1px solid #E5E7EB", zIndex: 1 }}>
              <tr>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Nama Instruktur</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Homebase Dojo</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Kontak</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Status</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563", textAlign: "right" }}>Aksi</th>
              </tr>
            </thead>
            <tbody>
              {coaches.map((c) => (
                <tr 
                  key={c.id}
                  style={{
                    backgroundColor: "#fff",
                    borderBottom: "1px solid #F3F4F6",
                    transition: "background-color 0.2s"
                  }}
                  onMouseOver={(e) => { e.currentTarget.style.backgroundColor = "#F9FAFB" }}
                  onMouseOut={(e) => { e.currentTarget.style.backgroundColor = "#fff" }}
                >
                  <td style={{ padding: "14px 16px" }}>
                    <div style={{ display: "flex", alignItems: "center", gap: "10px" }}>
                      <div style={{ width: "36px", height: "36px", borderRadius: "50%", backgroundColor: "#E5E7EB", display: "flex", alignItems: "center", justifyContent: "center", fontSize: "16px" }}>
                        🧑‍🏫
                      </div>
                      <div>
                        <div style={{ fontWeight: "600", color: "#111827" }}>{c.name}</div>
                        <div style={{ fontSize: "11px", color: "#6B7280", marginTop: "2px" }}>{c.sabuk}</div>
                      </div>
                    </div>
                  </td>
                  <td style={{ padding: "14px 16px", color: "#636E72" }}>{c.dojo}</td>
                  <td style={{ padding: "14px 16px", color: "#636E72" }}>{c.noHp || "-"}</td>
                  <td style={{ padding: "14px 16px" }}>
                    <span style={{ display: "inline-flex", alignItems: "center", gap: "6px", fontSize: "12px", fontWeight: "500", color: c.status === "Aktif" ? "#10B981" : "#EF4444" }}>
                      <span style={{ display: "block", width: "8px", height: "8px", borderRadius: "50%", backgroundColor: c.status === "Aktif" ? "#10B981" : "#EF4444" }}></span>
                      {c.status}
                    </span>
                  </td>
                  <td style={{ padding: "14px 16px", textAlign: "right" }}>
                    <div style={{ display: "flex", justifyContent: "flex-end", gap: "8px" }}>
                      <button
                        onClick={() => onEdit(c)}
                        style={{ padding: "6px 12px", backgroundColor: "#fff", border: "1px solid #D1D5DB", borderRadius: "6px", fontSize: "12px", fontWeight: "600", color: "#4B5563", cursor: "pointer", transition: "all 0.2s" }}
                        onMouseOver={(e) => { e.currentTarget.style.backgroundColor = "#F9FAFB"; e.currentTarget.style.color = "#111827" }}
                        onMouseOut={(e) => { e.currentTarget.style.backgroundColor = "#fff"; e.currentTarget.style.color = "#4B5563" }}
                      >Edit</button>
                      <button
                        onClick={() => onDelete(c.id)}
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
          {coaches.length === 0 && (
            <div style={{ padding: "40px", textAlign: "center", color: "#9CA3AF", fontSize: "13px" }}>
              Tidak ada data pelatih ditemukan.
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default PelatihView;
