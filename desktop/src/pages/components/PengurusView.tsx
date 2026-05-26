import React from "react";
import type { PengurusModel } from "../types";

interface PengurusViewProps {
  pengurus: PengurusModel[];
  onAdd: () => void;
  onEdit: (member: PengurusModel) => void;
  onDelete: (id: string) => void;
}

export const PengurusView: React.FC<PengurusViewProps> = ({ pengurus, onAdd, onEdit, onDelete }) => {
  return (
    <div className="dp-feature-view" style={{ animation: "fadeIn 0.3s ease-out" }}>
      <div className="dp-view-header" style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "24px" }}>
        <div>
          <h1 className="dp-view-title" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436", margin: "0 0 4px 0" }}>Struktur Kepengurusan Cabang</h1>
          <p className="dp-view-subtitle" style={{ fontSize: "13px", color: "#636E72", margin: 0 }}>Daftar Dewan Pengurus Harian INKAI Cabang Kabupaten Pasuruan Periode Aktif.</p>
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
          <span style={{ fontSize: "18px" }}>+</span> Tambah Pengurus
        </button>
      </div>

      <div className="dp-stats-mini-row" style={{ display: "flex", gap: "16px", marginBottom: "24px" }}>
        <div className="dp-stat-mini-card" style={{ flex: 1, backgroundColor: "#fff", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", boxShadow: "0 2px 8px rgba(0,0,0,0.02)", display: "flex", flexDirection: "column", gap: "4px" }}>
          <span className="dp-sm-label" style={{ fontSize: "11px", fontWeight: "700", color: "#6B7280", letterSpacing: "0.5px" }}>👔 TOTAL PENGURUS HARIAN</span>
          <span className="dp-sm-value" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436" }}>{pengurus.length}</span>
        </div>
        <div className="dp-stat-mini-card" style={{ flex: 1, backgroundColor: "#fff", padding: "16px", borderRadius: "12px", border: "1px solid #E5E7EB", boxShadow: "0 2px 8px rgba(0,0,0,0.02)", display: "flex", flexDirection: "column", gap: "4px" }}>
          <span className="dp-sm-label" style={{ fontSize: "11px", fontWeight: "700", color: "#10B981", letterSpacing: "0.5px" }}>🟢 STATUS KEPENGURUSAN</span>
          <span className="dp-sm-value" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436" }}>Periode Aktif</span>
        </div>
      </div>

      <div style={{ backgroundColor: "#fff", borderRadius: "16px", border: "1px solid #E5E7EB", boxShadow: "0 4px 20px rgba(0,0,0,0.03)", overflow: "hidden" }}>
        <div className="dp-table-container" style={{ overflowX: "auto" }}>
          <table className="dp-data-table" style={{ width: "100%", borderCollapse: "collapse", textAlign: "left", fontSize: "13px" }}>
            <thead style={{ position: "sticky", top: 0, backgroundColor: "#F9FAFB", borderBottom: "1px solid #E5E7EB", zIndex: 1 }}>
              <tr>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Nama Lengkap Pengurus</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Jabatan Utama</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Status</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563", textAlign: "right" }}>Aksi</th>
              </tr>
            </thead>
            <tbody>
              {pengurus.map((p) => (
                <tr 
                  key={p.id}
                  style={{
                    backgroundColor: "#fff",
                    borderBottom: "1px solid #F3F4F6",
                    transition: "background-color 0.2s"
                  }}
                  onMouseOver={(e) => { e.currentTarget.style.backgroundColor = "#F9FAFB" }}
                  onMouseOut={(e) => { e.currentTarget.style.backgroundColor = "#fff" }}
                >
                  <td style={{ padding: "14px 16px" }}>
                    <div style={{ display: "flex", alignItems: "center", gap: "12px" }}>
                      <div style={{ width: "36px", height: "36px", borderRadius: "50%", backgroundColor: "#FEF2F2", color: "#DC2626", display: "flex", alignItems: "center", justifyContent: "center", fontSize: "16px" }}>
                        👔
                      </div>
                      <div style={{ fontWeight: "700", color: "#111827", fontSize: "14px" }}>{p.name}</div>
                    </div>
                  </td>
                  <td style={{ padding: "14px 16px", color: "#4B5563", fontWeight: "500" }}>{p.role}</td>
                  <td style={{ padding: "14px 16px" }}>
                    <span style={{ display: "inline-flex", alignItems: "center", gap: "6px", fontSize: "12px", fontWeight: "600", color: "#10B981" }}>
                      <span style={{ display: "block", width: "8px", height: "8px", borderRadius: "50%", backgroundColor: "#10B981" }}></span>
                      Aktif
                    </span>
                  </td>
                  <td style={{ padding: "14px 16px", textAlign: "right" }}>
                    <div style={{ display: "flex", justifyContent: "flex-end", gap: "8px" }}>
                      <button
                        onClick={() => onEdit(p)}
                        style={{ padding: "6px 12px", backgroundColor: "#fff", border: "1px solid #D1D5DB", borderRadius: "6px", fontSize: "12px", fontWeight: "600", color: "#4B5563", cursor: "pointer", transition: "all 0.2s" }}
                        onMouseOver={(e) => { e.currentTarget.style.backgroundColor = "#F9FAFB"; e.currentTarget.style.color = "#111827" }}
                        onMouseOut={(e) => { e.currentTarget.style.backgroundColor = "#fff"; e.currentTarget.style.color = "#4B5563" }}
                      >Edit</button>
                      <button
                        onClick={() => onDelete(p.id)}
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
          {pengurus.length === 0 && (
            <div style={{ padding: "40px", textAlign: "center", color: "#9CA3AF", fontSize: "13px" }}>
              Tidak ada data pengurus ditemukan.
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default PengurusView;
