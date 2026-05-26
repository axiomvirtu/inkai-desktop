import React, { useState } from "react";
import type { DojoModel } from "../types";

interface DojoViewProps {
  dojos: DojoModel[];
  onAdd: () => void;
  onEdit: (dojo: DojoModel) => void;
  onDelete: (id: string) => void;
}

export const DojoView: React.FC<DojoViewProps> = ({ dojos, onAdd, onEdit, onDelete }) => {
  const [selectedDojoId, setSelectedDojoId] = useState<string>("1");
  const selectedDojo = dojos.find((d) => d.id === selectedDojoId) || dojos[0];

  return (
    <div className="dp-feature-view" style={{ animation: "fadeIn 0.3s ease-out" }}>
      <div className="dp-view-header" style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "24px" }}>
        <div>
          <h1 className="dp-view-title" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436", margin: "0 0 4px 0" }}>Pusat Informasi Dojo Cabang</h1>
          <p className="dp-view-subtitle" style={{ fontSize: "13px", color: "#636E72", margin: 0 }}>Kelola kepengurusan, domisili, dan statistik latihan tiap dojo.</p>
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
          <span style={{ fontSize: "18px" }}>+</span> Tambah Dojo
        </button>
      </div>

      <div className="dp-grid-row" style={{ display: "grid", gridTemplateColumns: "1.5fr 1fr", gap: "24px", alignItems: "start" }}>
        {/* Kiri: Tabel Dojo */}
        <div className="dp-grid-col flex-3" style={{ backgroundColor: "#fff", borderRadius: "16px", border: "1px solid #E5E7EB", boxShadow: "0 4px 20px rgba(0,0,0,0.03)", overflow: "hidden" }}>
          <div className="dp-table-container" style={{ overflowX: "auto" }}>
            <table className="dp-data-table" style={{ width: "100%", borderCollapse: "collapse", textAlign: "left", fontSize: "13px" }}>
              <thead style={{ position: "sticky", top: 0, backgroundColor: "#F9FAFB", borderBottom: "1px solid #E5E7EB", zIndex: 1 }}>
                <tr>
                  <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Dojo & Wilayah</th>
                  <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563", textAlign: "center" }}>Personil Aktif</th>
                  <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563", textAlign: "right" }}>Aksi</th>
                </tr>
              </thead>
              <tbody>
                {dojos.map((d) => (
                  <tr
                    key={d.id}
                    onClick={() => setSelectedDojoId(d.id)}
                    style={{
                      backgroundColor: selectedDojoId === d.id ? "#FEF2F2" : "#fff",
                      borderBottom: "1px solid #F3F4F6",
                      cursor: "pointer",
                      transition: "background-color 0.2s"
                    }}
                    onMouseOver={(e) => { if (selectedDojoId !== d.id) e.currentTarget.style.backgroundColor = "#F9FAFB" }}
                    onMouseOut={(e) => { if (selectedDojoId !== d.id) e.currentTarget.style.backgroundColor = "#fff" }}
                  >
                    <td style={{ padding: "14px 16px" }}>
                      <div style={{ display: "flex", alignItems: "center", gap: "12px" }}>
                        <div style={{ width: "40px", height: "40px", borderRadius: "8px", backgroundColor: "#FEE2E2", color: "#DC2626", display: "flex", alignItems: "center", justifyContent: "center", fontSize: "18px" }}>🥋</div>
                        <div>
                          <strong style={{ display: "block", fontSize: "14px", color: selectedDojoId === d.id ? "#B91C1C" : "#111827", marginBottom: "2px" }}>{d.name}</strong>
                          <span style={{ fontSize: "11px", color: "#6B7280" }}>{d.kota} • Ketua: {d.pengurus}</span>
                        </div>
                      </div>
                    </td>
                    <td style={{ padding: "14px 16px", textAlign: "center" }}>
                      <div style={{ display: "flex", justifyContent: "center", gap: "8px" }}>
                        <span style={{ backgroundColor: "#F3F4F6", padding: "4px 8px", borderRadius: "100px", fontSize: "11px", fontWeight: "600", color: "#4B5563" }}>{d.jumlahPelatih} Pelatih</span>
                        <span style={{ backgroundColor: "#E6F4EA", padding: "4px 8px", borderRadius: "100px", fontSize: "11px", fontWeight: "600", color: "#10B981" }}>{d.jumlahAtlet} Atlet</span>
                      </div>
                    </td>
                    <td style={{ padding: "14px 16px", textAlign: "right" }}>
                      <div style={{ display: "flex", justifyContent: "flex-end", gap: "8px" }}>
                        <button
                          onClick={(e) => { e.stopPropagation(); onEdit(d); }}
                          style={{ padding: "6px 12px", backgroundColor: "#fff", border: "1px solid #D1D5DB", borderRadius: "6px", fontSize: "12px", fontWeight: "600", color: "#4B5563", cursor: "pointer", transition: "all 0.2s" }}
                          onMouseOver={(e) => { e.currentTarget.style.backgroundColor = "#F9FAFB"; e.currentTarget.style.color = "#111827" }}
                          onMouseOut={(e) => { e.currentTarget.style.backgroundColor = "#fff"; e.currentTarget.style.color = "#4B5563" }}
                        >Edit</button>
                        <button
                          onClick={(e) => { e.stopPropagation(); onDelete(d.id); }}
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
          </div>
        </div>

        {/* Kanan: Rincian Dojo */}
        {selectedDojo && (
          <div className="dp-grid-col flex-2">
            <div className="dp-card" style={{ backgroundColor: "#fff", borderRadius: "16px", border: "1px solid #E5E7EB", boxShadow: "0 4px 20px rgba(0,0,0,0.03)", padding: "24px", position: "sticky", top: "24px" }}>
              <div
                className="dojo-cover-img"
                style={{
                  height: "120px",
                  background: "linear-gradient(135deg, #FEF2F2 0%, #FEE2E2 100%)",
                  borderRadius: "12px",
                  marginBottom: "20px",
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center",
                  color: "#B91C1C",
                  fontSize: "14px",
                  fontWeight: "800",
                  textTransform: "uppercase",
                  letterSpacing: "1px"
                }}
              >
                🥋 {selectedDojo.name}
              </div>

              <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "16px", marginBottom: "20px" }}>
                <div>
                  <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Tahun Berdiri</span>
                  <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedDojo.summary?.tahunBerdiri || "-"}</strong>
                </div>
                <div>
                  <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Nama Singkat</span>
                  <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedDojo.summary?.namaSingkat || "-"}</strong>
                </div>
                <div style={{ gridColumn: "1 / -1" }}>
                  <span style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px", fontWeight: "600" }}>Alamat Lengkap Dojo</span>
                  <strong style={{ fontSize: "13px", color: "#111827" }}>{selectedDojo.summary?.alamat || "-"}</strong>
                </div>
              </div>

              <div style={{ backgroundColor: "#F9FAFB", borderRadius: "12px", padding: "16px", marginBottom: "20px" }}>
                <h4 style={{ margin: "0 0 12px 0", fontSize: "13px", color: "#111827", fontWeight: "700", display: "flex", alignItems: "center", gap: "8px" }}>
                  <span style={{ color: "#E53E3E" }}>📞</span> Kontak & Struktur
                </h4>
                <div style={{ display: "grid", gap: "10px" }}>
                  <div style={{ display: "flex", justifyContent: "space-between", fontSize: "12px" }}>
                    <span style={{ color: "#6B7280" }}>Telepon/WA:</span>
                    <strong style={{ color: "#111827" }}>{selectedDojo.summary?.telepon || "-"}</strong>
                  </div>
                  <div style={{ display: "flex", justifyContent: "space-between", fontSize: "12px" }}>
                    <span style={{ color: "#6B7280" }}>Email Resmi:</span>
                    <strong style={{ color: "#111827" }}>{selectedDojo.summary?.email || "-"}</strong>
                  </div>
                  <div style={{ display: "flex", justifyContent: "space-between", fontSize: "12px", marginTop: "8px", paddingTop: "8px", borderTop: "1px dashed #E5E7EB" }}>
                    <span style={{ color: "#6B7280" }}>Ketua Dojo:</span>
                    <strong style={{ color: "#111827" }}>{selectedDojo.summary?.ketua || "-"}</strong>
                  </div>
                  <div style={{ display: "flex", justifyContent: "space-between", fontSize: "12px" }}>
                    <span style={{ color: "#6B7280" }}>Sekretaris:</span>
                    <strong style={{ color: "#111827" }}>{selectedDojo.summary?.sekretaris || "-"}</strong>
                  </div>
                  <div style={{ display: "flex", justifyContent: "space-between", fontSize: "12px" }}>
                    <span style={{ color: "#6B7280" }}>Bendahara:</span>
                    <strong style={{ color: "#111827" }}>{selectedDojo.summary?.bendahara || "-"}</strong>
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default DojoView;
