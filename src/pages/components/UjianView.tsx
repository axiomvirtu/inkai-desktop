import React, { useState } from "react";
import type { BeltExamSession, AthleteModel } from "../types";

interface UjianViewProps {
  sessions: BeltExamSession[];
  athletes: AthleteModel[];
  onUpdateResult: (sessionId: string, athleteId: string, result: any) => void;
}

export const UjianView: React.FC<UjianViewProps> = ({ sessions, athletes, onUpdateResult }) => {
  const [activeTab, setActiveTab] = useState<"sesi" | "peserta" | "kenaikan2">("sesi");
  const [selectedSessionId, setSelectedSessionId] = useState<string>("S02");
  const [examSearchQuery, setExamSearchQuery] = useState("");

  const activeSession = sessions.find((s) => s.id === selectedSessionId) || sessions[0];

  // Calculations for stats
  const totalParticipants = sessions.reduce((acc, curr) => acc + curr.participants.length, 0);
  const totalGraduated = sessions.reduce(
    (acc, curr) =>
      acc +
      curr.participants.filter((p) => p.result === "Lulus" || p.result === "Kenaikan 2 Tingkat").length,
    0
  );
  const graduationRate = totalParticipants > 0 ? Math.round((totalGraduated / totalParticipants) * 100) : 0;
  const totalDoubleSkip = sessions.reduce(
    (acc, curr) => acc + curr.participants.filter((p) => p.result === "Kenaikan 2 Tingkat").length,
    0
  );

  // Flattened participants for TAB 2
  const allParticipants = sessions.flatMap((s) =>
    s.participants.map((p) => ({
      ...p,
      sessionTitle: s.title,
      sessionDate: s.tanggal,
    }))
  );

  const filteredParticipants = allParticipants.filter((p) =>
    p.athleteName.toLowerCase().includes(examSearchQuery.toLowerCase())
  );

  // Candidates with double-skip for TAB 3
  const doubleSkips = allParticipants.filter((p) => p.result === "Kenaikan 2 Tingkat");

  return (
    <div className="dp-feature-view">
      <div className="dp-view-header">
        <div>
          <h1 className="dp-view-title">Sertifikasi & Ujian Kenaikan Sabuk</h1>
          <p className="dp-view-subtitle">Kelola penguji, data peserta ujian sabuk, dan riwayat kelulusan.</p>
        </div>
      </div>

      {/* Mini Stats Row */}
      <div className="dp-stats-mini-row">
        <div className="dp-stat-mini-card">
          <span className="dp-sm-label">SESI UJIAN BULAN INI</span>
          <span className="dp-sm-value">{sessions.filter((s) => s.status !== "Selesai").length} Sesi</span>
        </div>
        <div className="dp-stat-mini-card">
          <span className="dp-sm-label">TOTAL PESERTA TERDAFTAR</span>
          <span className="dp-sm-value">{totalParticipants} Atlet</span>
        </div>
        <div className="dp-stat-mini-card">
          <span className="dp-sm-label">PERSENTASE KELULUSAN</span>
          <span className="dp-sm-value">{graduationRate}%</span>
        </div>
        <div className="dp-stat-mini-card">
          <span className="dp-sm-label">KENAIKAN 2 TINGKAT (DOUBLE SKIP)</span>
          <span className="dp-sm-value" style={{ color: "#E67E22" }}>
            ⭐ {totalDoubleSkip} Atlet
          </span>
        </div>
      </div>

      {/* Tab Navigation */}
      <div
        className="dp-tabbar"
        style={{
          display: "flex",
          borderBottom: "1px solid #E5E7EB",
          marginBottom: "20px",
          gap: "24px",
        }}
      >
        <button
          className={`dp-tab-item ${activeTab === "sesi" ? "active" : ""}`}
          style={{
            padding: "10px 0",
            background: "none",
            border: "none",
            borderBottom: activeTab === "sesi" ? "2.5px solid #9B1B1B" : "2.5px solid transparent",
            fontWeight: activeTab === "sesi" ? "700" : "600",
            color: activeTab === "sesi" ? "#9B1B1B" : "#636E72",
            cursor: "pointer",
            fontSize: "14px",
          }}
          onClick={() => setActiveTab("sesi")}
        >
          Sesi Ujian & Detail Kelulusan
        </button>
        <button
          className={`dp-tab-item ${activeTab === "peserta" ? "active" : ""}`}
          style={{
            padding: "10px 0",
            background: "none",
            border: "none",
            borderBottom: activeTab === "peserta" ? "2.5px solid #9B1B1B" : "2.5px solid transparent",
            fontWeight: activeTab === "peserta" ? "700" : "600",
            color: activeTab === "peserta" ? "#9B1B1B" : "#636E72",
            cursor: "pointer",
            fontSize: "14px",
          }}
          onClick={() => setActiveTab("peserta")}
        >
          Roster Peserta & Hasil
        </button>
        <button
          className={`dp-tab-item ${activeTab === "kenaikan2" ? "active" : ""}`}
          style={{
            padding: "10px 0",
            background: "none",
            border: "none",
            borderBottom: activeTab === "kenaikan2" ? "2.5px solid #9B1B1B" : "2.5px solid transparent",
            fontWeight: activeTab === "kenaikan2" ? "700" : "600",
            color: activeTab === "kenaikan2" ? "#9B1B1B" : "#636E72",
            cursor: "pointer",
            fontSize: "14px",
          }}
          onClick={() => setActiveTab("kenaikan2")}
        >
          Kenaikan 2 Tingkat (Double Skip)
        </button>
      </div>

      {/* Tab Contents */}
      {activeTab === "sesi" && (
        <div className="dp-grid-row">
          {/* Left panel: Sesi Ujian List */}
          <div className="dp-grid-col flex-2">
            <div className="dp-table-container">
              <table className="dp-data-table">
                <thead>
                  <tr>
                    <th>Agenda Sesi Ujian</th>
                    <th>Status</th>
                  </tr>
                </thead>
                <tbody>
                  {sessions.map((s) => (
                    <tr
                      key={s.id}
                      className={`dp-table-row ${selectedSessionId === s.id ? "selected" : ""}`}
                      onClick={() => setSelectedSessionId(s.id)}
                    >
                      <td>
                        <div style={{ display: "flex", flexDirection: "column" }}>
                          <strong>{s.title}</strong>
                          <span style={{ fontSize: "11px", color: "#636E72" }}>📍 {s.dojo}</span>
                          <span style={{ fontSize: "11px", color: "#636E72" }}>📅 {s.tanggal}</span>
                        </div>
                      </td>
                      <td>
                        <span
                          className={`dp-status-pill ${
                            s.status === "Selesai"
                              ? "aktif"
                              : s.status === "Terjadwal"
                              ? "pending"
                              : "belumbayar"
                          }`}
                        >
                          {s.status}
                        </span>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {/* Right panel: Details of Selected Session */}
          {activeSession && (
            <div className="dp-grid-col flex-3">
              <div className="dp-card">
                <div style={{ borderBottom: "1px solid #eee", paddingBottom: "12px", marginBottom: "16px" }}>
                  <h3 className="dp-card-title">{activeSession.title}</h3>
                  <p style={{ margin: "4px 0 0 0", fontSize: "12px", color: "#636E72" }}>
                    Dojo Pelaksanaan: {activeSession.dojo} • Penguji Utama: {activeSession.pelatih}
                  </p>
                </div>

                <h4 style={{ fontSize: "13px", color: "#2D3436", marginBottom: "12px" }}>Roster Kandidat Atlet & Hasil Ujian</h4>
                <div style={{ display: "flex", flexDirection: "column", gap: "10px" }}>
                  {activeSession.participants.map((p) => (
                    <div
                      key={p.athleteId}
                      style={{
                        display: "flex",
                        justifyContent: "space-between",
                        alignItems: "center",
                        padding: "10px 14px",
                        border: "1px solid #E5E7EB",
                        borderRadius: "8px",
                        backgroundColor: "#FAFBFB",
                      }}
                    >
                      <div>
                        <strong style={{ fontSize: "13px", color: "#2D3436" }}>{p.athleteName}</strong>
                        <div style={{ fontSize: "11px", color: "#636E72", marginTop: "2px" }}>
                          Sabuk Awal: <strong>{p.sabukAwal}</strong> ➔ Target: <strong>{p.sabukTarget}</strong>
                        </div>
                      </div>
                      <div>
                        {activeSession.status === "Selesai" ? (
                          <span
                            className={`dp-status-pill ${
                              p.result === "Lulus" || p.result === "Kenaikan 2 Tingkat" ? "aktif" : "belumbayar"
                            }`}
                          >
                            {p.result}
                          </span>
                        ) : (
                          <select
                            value={p.result}
                            onChange={(e) => onUpdateResult(activeSession.id, p.athleteId, e.target.value)}
                            style={{
                              fontSize: "12px",
                              padding: "4px 8px",
                              borderRadius: "6px",
                              border: "1px solid #D1D5DB",
                              backgroundColor: "#fff",
                            }}
                          >
                            <option value="Belum Ujian">Belum Ujian</option>
                            <option value="Lulus">Lulus</option>
                            <option value="Kenaikan 2 Tingkat">Kenaikan 2 Tingkat</option>
                            <option value="Mengulang">Mengulang</option>
                          </select>
                        )}
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}
        </div>
      )}

      {activeTab === "peserta" && (
        <div className="dp-card">
          <div
            className="dp-filters-bar"
            style={{
              boxShadow: "none",
              border: "1px solid #E5E7EB",
              padding: "8px 12px",
              borderRadius: "8px",
              marginBottom: "16px",
            }}
          >
            <div className="dp-search-wrapper" style={{ flex: 1 }}>
              <span>🔍</span>
              <input
                type="text"
                placeholder="Cari nama peserta ujian..."
                value={examSearchQuery}
                onChange={(e) => setExamSearchQuery(e.target.value)}
                style={{ border: "none", background: "none", width: "100%", paddingLeft: "10px" }}
              />
            </div>
          </div>

          <div className="dp-table-container">
            <table className="dp-data-table">
              <thead>
                <tr>
                  <th>Nama Atlet</th>
                  <th>Agenda Ujian</th>
                  <th>Tanggal</th>
                  <th>Kyu/DAN Awal</th>
                  <th>Target Sabuk</th>
                  <th>Hasil Ujian</th>
                </tr>
              </thead>
              <tbody>
                {filteredParticipants.map((p, idx) => (
                  <tr key={idx}>
                    <td>
                      <strong>{p.athleteName}</strong>
                    </td>
                    <td>{p.sessionTitle}</td>
                    <td>{p.sessionDate}</td>
                    <td>{p.sabukAwal}</td>
                    <td>{p.sabukTarget}</td>
                    <td>
                      <span
                        className={`dp-status-pill ${
                          p.result === "Lulus" || p.result === "Kenaikan 2 Tingkat"
                            ? "aktif"
                            : p.result === "Belum Ujian"
                            ? "pending"
                            : "belumbayar"
                        }`}
                      >
                        {p.result}
                      </span>
                    </td>
                  </tr>
                ))}
                {filteredParticipants.length === 0 && (
                  <tr>
                    <td colSpan={6} className="dp-table-empty">
                      Tidak ada data peserta ujian yang ditemukan.
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {activeTab === "kenaikan2" && (
        <div className="dp-grid-row">
          <div className="dp-grid-col flex-3">
            <div className="dp-card">
              <h3 className="dp-card-title" style={{ marginBottom: "16px" }}>
                Roster Atlet Berprestasi (Kenaikan 2 Tingkat)
              </h3>
              <p style={{ fontSize: "12.5px", color: "#636E72", marginBottom: "20px" }}>
                Kenaikan dua tingkatan sabuk sekaligus diberikan kepada karateka yang menunjukkan penguasaan kihon, kumite,
                dan kata di atas rata-rata standar penguji cabang.
              </p>

              <div
                style={{
                  display: "grid",
                  gridTemplateColumns: "repeat(auto-fill, minmax(240px, 1fr))",
                  gap: "14px",
                }}
              >
                {doubleSkips.map((p, idx) => (
                  <div
                    key={idx}
                    style={{
                      border: "1px solid rgba(230, 126, 34, 0.25)",
                      borderRadius: "10px",
                      padding: "16px",
                      backgroundColor: "#FFFDF9",
                      boxShadow: "0 2px 6px rgba(230, 126, 34, 0.05)",
                    }}
                  >
                    <div style={{ fontSize: "24px", marginBottom: "8px" }}>🎖️</div>
                    <h4 style={{ margin: "0 0 6px 0", fontSize: "14px", fontWeight: "700", color: "#D35400" }}>
                      {p.athleteName}
                    </h4>
                    <p style={{ margin: "2px 0", fontSize: "12px", color: "#2D3436" }}>
                      Dari Sabuk <strong>{p.sabukAwal}</strong> ke Sabuk <strong>{p.sabukTarget}</strong>
                    </p>
                    <p style={{ margin: "2px 0", fontSize: "11px", color: "#7F8C8D" }}>Sesi: {p.sessionTitle}</p>
                    <p style={{ margin: "2px 0", fontSize: "11px", color: "#7F8C8D" }}>Tanggal Ujian: {p.sessionDate}</p>
                  </div>
                ))}

                {doubleSkips.length === 0 && (
                  <p style={{ gridColumn: "1/-1", textAlign: "center", color: "#B2BEC3", padding: "20px 0", fontSize: "12px" }}>
                    Belum ada riwayat atlet dengan kelulusan Kenaikan 2 Tingkat.
                  </p>
                )}
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default UjianView;
