import React, { useState } from "react";
import type { DojoModel, NotificationModel } from "../types";
import { apiUrl } from "../../config";
import { portalRequest } from "../../tauriApi";

interface FeeItem {
  id: string;
  name: string;
  amount: string;
  deadline: string;
}

interface NotifikasiViewProps {
  dojos: DojoModel[];
  notifications: NotificationModel[];
  triggerNotification: (msg: string) => void;
  userRole?: string;
}

export const NotifikasiView: React.FC<NotifikasiViewProps> = ({
  dojos,
  notifications,
  triggerNotification,
  userRole = "admin"
}) => {
  const [title, setTitle] = useState("");
  const [message, setMessage] = useState("");
  // TargetRole now uses an array for checkboxes
  const [targetRoles, setTargetRoles] = useState<string[]>([]);
  const [eventDate, setEventDate] = useState("");
  
  const [hasFee, setHasFee] = useState(false);
  const [fees, setFees] = useState<FeeItem[]>([]);
  
  const [isSending, setIsSending] = useState(false);

  const handleAddFee = () => {
    setFees([...fees, { id: Date.now().toString(), name: "", amount: "", deadline: "" }]);
  };

  const handleRemoveFee = (id: string) => {
    setFees(fees.filter(f => f.id !== id));
  };

  const handleFeeChange = (id: string, field: keyof FeeItem, value: string) => {
    setFees(fees.map(f => f.id === id ? { ...f, [field]: value } : f));
  };

  const handleSendNotification = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!title.trim() || !message.trim()) {
      triggerNotification("Judul dan isi pesan utama wajib diisi.");
      return;
    }

    if (targetRoles.length === 0) {
      triggerNotification("Harap pilih minimal 1 peran target penerima.");
      return;
    }

    if (hasFee && fees.length === 0) {
      triggerNotification("Anda memilih ada biaya, harap tambahkan minimal 1 rincian biaya.");
      return;
    }

    setIsSending(true);

    let finalMessage = message.trim();
    
    if (eventDate) {
      finalMessage += `\n\n📅 Tanggal Kegiatan: ${new Date(eventDate).toLocaleDateString("id-ID", { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' })}`;
    }

    if (hasFee && fees.length > 0) {
      finalMessage += `\n\n💰 RINCIAN BIAYA:`;
      fees.forEach((fee, idx) => {
        const feeName = fee.name || "Biaya Lainnya";
        const feeAmount = fee.amount ? parseInt(fee.amount.replace(/\D/g, '') || "0").toLocaleString("id-ID") : "0";
        const feeDeadline = fee.deadline ? new Date(fee.deadline).toLocaleDateString("id-ID", { day: 'numeric', month: 'long', year: 'numeric' }) : "-";
        finalMessage += `\n${idx + 1}. ${feeName} - Rp ${feeAmount} (Batas: ${feeDeadline})`;
      });
    }

    try {
      const data = await portalRequest<any>(apiUrl("/api/notifications"), {
        method: "POST",
        body: {
          title,
          message: finalMessage,
          dojo_id: "", // Dojo dropdown removed per request
          target_roles: targetRoles,
        },
      });

      if (data?.success) {
        triggerNotification("Notifikasi Push berhasil dikirim ke perangkat tujuan!");
        setTitle("");
        setMessage("");
        setTargetRoles([]);
        setEventDate("");
        setHasFee(false);
        setFees([]);
      } else {
        throw new Error(data?.message || "Gagal mengirim notifikasi");
      }
    } catch (err: any) {
      triggerNotification(`Terjadi kesalahan: ${err.message}`);
    } finally {
      setIsSending(false);
    }
  };

  return (
    <div className="dp-feature-view" style={{ animation: "fadeIn 0.3s ease-out" }}>
      <div className="dp-view-header" style={{ marginBottom: "24px" }}>
        <div>
          <h1 className="dp-view-title" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436", margin: "0 0 4px 0" }}>
            Pusat Penyiaran Notifikasi (Push)
          </h1>
          <p className="dp-view-subtitle" style={{ fontSize: "13px", color: "#636E72", margin: 0 }}>
            Komunikasi › Siarkan pengumuman berstruktur langsung ke layar HP
          </p>
        </div>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "1.2fr 0.8fr", gap: "24px", alignItems: "start" }}>
        
        {/* Form Kirim Notifikasi */}
        <div style={{
          backgroundColor: "#fff",
          borderRadius: "16px",
          border: "1px solid #E5E7EB",
          boxShadow: "0 4px 20px rgba(0,0,0,0.03)",
          padding: "24px",
        }}>
          <h3 style={{ margin: "0 0 16px 0", fontSize: "16px", fontWeight: "700", color: "#2D3436", display: "flex", alignItems: "center", gap: "8px" }}>
            <span style={{ fontSize: "20px" }}>📡</span> Buat Siaran Baru
          </h3>
          
          <form onSubmit={handleSendNotification}>
            
            <div className="dp-form-group">
              <label style={{ display: "block", fontSize: "13px", fontWeight: "600", color: "#4B5563", marginBottom: "8px" }}>1. Judul Pengumuman *</label>
              <input
                type="text"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="Contoh: Ujian Sabuk, Event Kejuaraan..."
                required
                style={{ width: "100%", padding: "10px 12px", border: "1px solid #D1D5DB", borderRadius: "8px", fontSize: "14px", outline: "none" }}
              />
            </div>

            {/* Target Role Checkboxes based on RBAC */}
            <div className="dp-form-group" style={{ marginTop: "16px" }}>
              <label style={{ display: "block", fontSize: "13px", fontWeight: "600", color: "#4B5563", marginBottom: "8px" }}>2. Target Role Penerima *</label>
              <div style={{ display: "flex", flexWrap: "wrap", gap: "16px", padding: "12px", border: "1px solid #E5E7EB", borderRadius: "8px", backgroundColor: "#F9FAFB" }}>
                
                {/* ADMIN OPTIONS */}
                {(userRole.toLowerCase() === "admin") && (
                  <>
                    <label style={{ display: "flex", alignItems: "center", gap: "6px", fontSize: "13px", cursor: "pointer" }}>
                      <input type="checkbox" checked={targetRoles.includes("Semua")} onChange={(e) => {
                        if (e.target.checked) setTargetRoles([...targetRoles, "Semua"]);
                        else setTargetRoles(targetRoles.filter(r => r !== "Semua"));
                      }} /> Semua (Broadcast)
                    </label>
                    <label style={{ display: "flex", alignItems: "center", gap: "6px", fontSize: "13px", cursor: "pointer" }}>
                      <input type="checkbox" checked={targetRoles.includes("Pengurus Cabang")} onChange={(e) => {
                        if (e.target.checked) setTargetRoles([...targetRoles, "Pengurus Cabang"]);
                        else setTargetRoles(targetRoles.filter(r => r !== "Pengurus Cabang"));
                      }} /> Pengurus Cabang
                    </label>
                    <label style={{ display: "flex", alignItems: "center", gap: "6px", fontSize: "13px", cursor: "pointer" }}>
                      <input type="checkbox" checked={targetRoles.includes("Pengurus Dojo")} onChange={(e) => {
                        if (e.target.checked) setTargetRoles([...targetRoles, "Pengurus Dojo"]);
                        else setTargetRoles(targetRoles.filter(r => r !== "Pengurus Dojo"));
                      }} /> Pengurus Dojo
                    </label>
                    <label style={{ display: "flex", alignItems: "center", gap: "6px", fontSize: "13px", cursor: "pointer" }}>
                      <input type="checkbox" checked={targetRoles.includes("Pelatih")} onChange={(e) => {
                        if (e.target.checked) setTargetRoles([...targetRoles, "Pelatih"]);
                        else setTargetRoles(targetRoles.filter(r => r !== "Pelatih"));
                      }} /> Pelatih
                    </label>
                    <label style={{ display: "flex", alignItems: "center", gap: "6px", fontSize: "13px", cursor: "pointer" }}>
                      <input type="checkbox" checked={targetRoles.includes("Orang Tua")} onChange={(e) => {
                        if (e.target.checked) setTargetRoles([...targetRoles, "Orang Tua"]);
                        else setTargetRoles(targetRoles.filter(r => r !== "Orang Tua"));
                      }} /> Orang Tua / Wali
                    </label>
                  </>
                )}

                {/* PENGURUS CABANG OPTIONS */}
                {(userRole.toLowerCase() === "pengurus cabang") && (
                  <>
                    <label style={{ display: "flex", alignItems: "center", gap: "6px", fontSize: "13px", cursor: "pointer" }}>
                      <input type="checkbox" checked={targetRoles.includes("Pengurus Cabang")} onChange={(e) => {
                        if (e.target.checked) setTargetRoles([...targetRoles, "Pengurus Cabang"]);
                        else setTargetRoles(targetRoles.filter(r => r !== "Pengurus Cabang"));
                      }} /> Pengurus Cabang
                    </label>
                    <label style={{ display: "flex", alignItems: "center", gap: "6px", fontSize: "13px", cursor: "pointer" }}>
                      <input type="checkbox" checked={targetRoles.includes("Pengurus Dojo")} onChange={(e) => {
                        if (e.target.checked) setTargetRoles([...targetRoles, "Pengurus Dojo"]);
                        else setTargetRoles(targetRoles.filter(r => r !== "Pengurus Dojo"));
                      }} /> Pengurus Dojo
                    </label>
                  </>
                )}

                {/* PENGURUS DOJO OPTIONS */}
                {(userRole.toLowerCase() === "pengurus dojo" || userRole.toLowerCase() === "pengurus") && (
                  <>
                    <label style={{ display: "flex", alignItems: "center", gap: "6px", fontSize: "13px", cursor: "pointer" }}>
                      <input type="checkbox" checked={targetRoles.includes("Pelatih")} onChange={(e) => {
                        if (e.target.checked) setTargetRoles([...targetRoles, "Pelatih"]);
                        else setTargetRoles(targetRoles.filter(r => r !== "Pelatih"));
                      }} /> Pelatih
                    </label>
                    <label style={{ display: "flex", alignItems: "center", gap: "6px", fontSize: "13px", cursor: "pointer" }}>
                      <input type="checkbox" checked={targetRoles.includes("Orang Tua")} onChange={(e) => {
                        if (e.target.checked) setTargetRoles([...targetRoles, "Orang Tua"]);
                        else setTargetRoles(targetRoles.filter(r => r !== "Orang Tua"));
                      }} /> Orang Tua / Wali
                    </label>
                  </>
                )}
              </div>
            </div>

            <hr style={{ border: 0, borderTop: "1px solid #E5E7EB", margin: "24px 0" }} />

            {/* 4. Isi Pesan & 5. Tanggal */}
            <div className="dp-form-group">
              <label style={{ display: "block", fontSize: "13px", fontWeight: "600", color: "#4B5563", marginBottom: "8px" }}>Isi Teks Pengumuman *</label>
              <textarea
                value={message}
                onChange={(e) => setMessage(e.target.value)}
                placeholder="Tulis deskripsi atau pesan lengkap di sini..."
                required
                rows={4}
                style={{ width: "100%", padding: "10px 12px", border: "1px solid #D1D5DB", borderRadius: "8px", fontSize: "14px", outline: "none", resize: "vertical" }}
              />
            </div>
            
            <div className="dp-form-group" style={{ marginTop: "16px" }}>
              <label style={{ display: "block", fontSize: "13px", fontWeight: "600", color: "#4B5563", marginBottom: "8px" }}>Tanggal Kegiatan (Jika Ada)</label>
              <input
                type="date"
                value={eventDate}
                onChange={(e) => setEventDate(e.target.value)}
                style={{ width: "100%", padding: "10px 12px", border: "1px solid #D1D5DB", borderRadius: "8px", fontSize: "14px", outline: "none" }}
              />
            </div>

            <hr style={{ border: 0, borderTop: "1px solid #E5E7EB", margin: "24px 0" }} />

            {/* 3. Komponen Biaya Dinamis */}
            <div className="dp-form-group">
              <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", marginBottom: "12px" }}>
                <label style={{ display: "block", fontSize: "14px", fontWeight: "700", color: "#2D3436", margin: 0 }}>Apakah ada biaya yang dikenakan?</label>
                <div style={{ display: "flex", gap: "16px" }}>
                  <label style={{ display: "flex", alignItems: "center", gap: "4px", fontSize: "13px", cursor: "pointer" }}>
                    <input type="radio" checked={hasFee} onChange={() => { setHasFee(true); if(fees.length === 0) handleAddFee(); }} /> Ya
                  </label>
                  <label style={{ display: "flex", alignItems: "center", gap: "4px", fontSize: "13px", cursor: "pointer" }}>
                    <input type="radio" checked={!hasFee} onChange={() => { setHasFee(false); setFees([]); }} /> Tidak Ada
                  </label>
                </div>
              </div>

              {hasFee && (
                <div style={{ backgroundColor: "#F9FAFB", border: "1px solid #E5E7EB", borderRadius: "12px", padding: "16px", marginTop: "12px" }}>
                  {fees.map((fee, index) => (
                    <div key={fee.id} style={{ display: "grid", gridTemplateColumns: "2fr 1fr 1fr auto", gap: "12px", alignItems: "end", marginBottom: index < fees.length - 1 ? "16px" : "0" }}>
                      <div>
                        <label style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px" }}>Nama Pembayaran</label>
                        <input type="text" value={fee.name} onChange={(e) => handleFeeChange(fee.id, "name", e.target.value)} placeholder="Misal: Pendaftaran" style={{ width: "100%", padding: "8px 10px", border: "1px solid #D1D5DB", borderRadius: "6px", fontSize: "13px" }} required />
                      </div>
                      <div>
                        <label style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px" }}>Biaya (Rp)</label>
                        <input type="number" value={fee.amount} onChange={(e) => handleFeeChange(fee.id, "amount", e.target.value)} placeholder="0" style={{ width: "100%", padding: "8px 10px", border: "1px solid #D1D5DB", borderRadius: "6px", fontSize: "13px" }} required min="0" />
                      </div>
                      <div>
                        <label style={{ display: "block", fontSize: "11px", color: "#6B7280", marginBottom: "4px" }}>Batas Bayar</label>
                        <input type="date" value={fee.deadline} onChange={(e) => handleFeeChange(fee.id, "deadline", e.target.value)} style={{ width: "100%", padding: "8px 10px", border: "1px solid #D1D5DB", borderRadius: "6px", fontSize: "13px" }} required />
                      </div>
                      <button type="button" onClick={() => handleRemoveFee(fee.id)} style={{ padding: "8px", backgroundColor: "#FEE2E2", color: "#EF4444", border: "none", borderRadius: "6px", cursor: "pointer", height: "36px", display: "flex", alignItems: "center", justifyContent: "center" }} title="Hapus Biaya">
                        ✖
                      </button>
                    </div>
                  ))}
                  
                  <button type="button" onClick={handleAddFee} style={{ marginTop: "16px", padding: "8px 16px", backgroundColor: "#fff", border: "1px dashed #D1D5DB", borderRadius: "6px", color: "#4B5563", fontSize: "12px", fontWeight: "600", cursor: "pointer", width: "100%" }}>
                    + Tambah Biaya Lain
                  </button>
                </div>
              )}
            </div>

            <button
              type="submit"
              disabled={isSending}
              className="dp-primary-btn"
              style={{
                width: "100%",
                marginTop: "32px",
                padding: "14px",
                fontSize: "15px",
                fontWeight: "700",
                backgroundColor: isSending ? "#E5E7EB" : "#10B981",
                color: isSending ? "#9CA3AF" : "#fff",
                border: "none",
                borderRadius: "8px",
                cursor: isSending ? "not-allowed" : "pointer",
                boxShadow: isSending ? "none" : "0 4px 12px rgba(16, 185, 129, 0.3)",
                transition: "all 0.2s"
              }}
            >
              {isSending ? "⏳ Sedang Merangkai & Mengirim..." : "🚀 Kirim Push Notifikasi Sekarang"}
            </button>
          </form>
        </div>

        {/* Riwayat Notifikasi Terakhir */}
        <div style={{
          backgroundColor: "#fff",
          borderRadius: "16px",
          border: "1px solid #E5E7EB",
          boxShadow: "0 4px 20px rgba(0,0,0,0.03)",
          padding: "24px",
          display: "flex",
          flexDirection: "column",
          position: "sticky",
          top: "24px"
        }}>
          <h3 style={{ margin: "0 0 16px 0", fontSize: "16px", fontWeight: "700", color: "#2D3436", display: "flex", alignItems: "center", gap: "8px" }}>
            <span style={{ fontSize: "20px" }}>📜</span> Riwayat Siaran Teks
          </h3>
          
          <div style={{ flex: 1, overflowY: "auto", paddingRight: "4px", maxHeight: "600px" }}>
            {notifications && notifications.length > 0 ? (
              <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
                {notifications.slice(0, 10).map((notif, idx) => (
                  <div key={idx} style={{
                    padding: "14px 16px",
                    borderRadius: "12px",
                    border: "1px solid #F3F4F6",
                    backgroundColor: "#FAFAFA"
                  }}>
                    <p style={{ margin: "0 0 10px 0", fontSize: "13px", color: "#2D3436", lineHeight: "1.5", fontWeight: 500, whiteSpace: "pre-line" }}>{notif.message}</p>
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", fontSize: "11px", color: "#9CA3AF" }}>
                      <span>{notif.timestamp}</span>
                      <span style={{ backgroundColor: "#E6F4EA", color: "#10B981", padding: "2px 8px", borderRadius: "10px", fontWeight: 600 }}>Terkirim</span>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <div style={{ textAlign: "center", padding: "40px 0", color: "#9CA3AF" }}>
                <div style={{ fontSize: "32px", marginBottom: "8px" }}>📭</div>
                <p style={{ fontSize: "13px" }}>Belum ada riwayat notifikasi di awan.</p>
              </div>
            )}
          </div>
        </div>

      </div>
    </div>
  );
};

export default NotifikasiView;
