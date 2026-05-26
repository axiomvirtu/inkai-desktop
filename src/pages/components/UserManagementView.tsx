import React, { useState } from "react";
import type { UserModel } from "../types";

interface UserManagementViewProps {
  users: UserModel[];
  onCreate: (data: any) => Promise<boolean>;
  onUpdate: (id: string, data: any) => Promise<boolean>;
  onDelete: (id: string) => Promise<boolean>;
  triggerNotification: (msg: string) => void;
}

export const UserManagementView: React.FC<UserManagementViewProps> = ({
  users,
  onCreate,
  onUpdate,
  onDelete,
  triggerNotification,
}) => {
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [editingUser, setEditingUser] = useState<UserModel | null>(null);

  const [formName, setFormName] = useState("");
  const [formEmail, setFormEmail] = useState("");
  const [formRole, setFormRole] = useState("pengurus_cabang");
  const [formPassword, setFormPassword] = useState("");

  const openAddModal = () => {
    setEditingUser(null);
    setFormName("");
    setFormEmail("");
    setFormRole("pengurus_cabang");
    setFormPassword("");
    setIsModalOpen(true);
  };

  const openEditModal = (user: UserModel) => {
    setEditingUser(user);
    setFormName(user.name);
    setFormEmail(user.email);
    setFormRole(user.role);
    setFormPassword(""); // Kosongkan password, hanya diisi jika ingin reset
    setIsModalOpen(true);
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!formName.trim() || !formEmail.trim() || !formRole) {
      triggerNotification("Mohon lengkapi kolom bertanda bintang (*).");
      return;
    }

    const payload: any = {
      name: formName,
      email: formEmail,
      role: formRole,
      is_active: 1,
    };

    if (formPassword.trim()) {
      payload.password = formPassword;
    }

    if (editingUser) {
      const success = await onUpdate(editingUser.id, payload);
      if (success) {
        triggerNotification(`Akun ${formName} berhasil diperbarui!`);
        setIsModalOpen(false);
      } else {
        triggerNotification("Gagal memperbarui akun user.");
      }
    } else {
      if (!formPassword.trim()) {
        triggerNotification("Kata sandi wajib diisi untuk akun baru.");
        return;
      }
      const success = await onCreate(payload);
      if (success) {
        triggerNotification(`Akun baru ${formName} berhasil dibuat!`);
        setIsModalOpen(false);
      } else {
        triggerNotification("Gagal membuat akun baru.");
      }
    }
  };

  const getRoleLabel = (role: string) => {
    switch (role.toLowerCase()) {
      case "admin":
        return "Administrator";
      case "pengurus_cabang":
      case "pengurus":
        return "Pengurus Cabang";
      case "pelatih":
        return "Pelatih Dojo";
      case "orang_tua":
      case "orang tua":
        return "Orang Tua Atlet";
      default:
        return role;
    }
  };

  return (
    <div className="dp-feature-view" style={{ animation: "fadeIn 0.3s ease-out" }}>
      <div className="dp-view-header" style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "24px" }}>
        <div>
          <h1 className="dp-view-title" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436", margin: "0 0 4px 0" }}>Manajemen Akun Pengguna</h1>
          <p className="dp-view-subtitle" style={{ fontSize: "13px", color: "#636E72", margin: 0 }}>Kelola otentikasi login, hak akses, dan peran untuk semua akun di portal sistem.</p>
        </div>
        <button 
          onClick={openAddModal}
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
          <span style={{ fontSize: "18px" }}>+</span> Akun Baru
        </button>
      </div>

      <div style={{ backgroundColor: "#fff", borderRadius: "16px", border: "1px solid #E5E7EB", boxShadow: "0 4px 20px rgba(0,0,0,0.03)", overflow: "hidden" }}>
        <div className="dp-table-container" style={{ overflowX: "auto" }}>
          <table className="dp-data-table" style={{ width: "100%", borderCollapse: "collapse", textAlign: "left", fontSize: "13px" }}>
            <thead style={{ position: "sticky", top: 0, backgroundColor: "#F9FAFB", borderBottom: "1px solid #E5E7EB", zIndex: 1 }}>
              <tr>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Nama Pengguna</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Alamat Email</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563" }}>Hak Akses / Peran</th>
                <th style={{ padding: "14px 16px", fontWeight: "600", color: "#4B5563", textAlign: "right" }}>Aksi</th>
              </tr>
            </thead>
            <tbody>
              {users.map((u) => (
                <tr 
                  key={u.id}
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
                        👤
                      </div>
                      <strong style={{ fontWeight: "700", color: "#111827", fontSize: "14px" }}>{u.name}</strong>
                    </div>
                  </td>
                  <td style={{ padding: "14px 16px", color: "#636E72" }}>{u.email}</td>
                  <td style={{ padding: "14px 16px" }}>
                    <span style={{ 
                      backgroundColor: u.role === "admin" ? "#FEF2F2" : "#F3F4F6", 
                      color: u.role === "admin" ? "#DC2626" : "#4B5563", 
                      padding: "4px 10px", borderRadius: "100px", fontSize: "11px", fontWeight: "600" 
                    }}>
                      {getRoleLabel(u.role)}
                    </span>
                  </td>
                  <td style={{ padding: "14px 16px", textAlign: "right" }}>
                    <div style={{ display: "flex", justifyContent: "flex-end", gap: "8px" }}>
                      <button
                        onClick={() => openEditModal(u)}
                        style={{ padding: "6px 12px", backgroundColor: "#fff", border: "1px solid #D1D5DB", borderRadius: "6px", fontSize: "12px", fontWeight: "600", color: "#4B5563", cursor: "pointer", transition: "all 0.2s" }}
                        onMouseOver={(e) => { e.currentTarget.style.backgroundColor = "#F9FAFB"; e.currentTarget.style.color = "#111827" }}
                        onMouseOut={(e) => { e.currentTarget.style.backgroundColor = "#fff"; e.currentTarget.style.color = "#4B5563" }}
                      >Edit</button>
                      <button
                        onClick={() => onDelete(u.id)}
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
          {users.length === 0 && (
            <div style={{ padding: "40px", textAlign: "center", color: "#9CA3AF", fontSize: "13px" }}>
              Tidak ada data akun pengguna.
            </div>
          )}
        </div>
      </div>

      {/* Modal Form */}
      {isModalOpen && (
        <div className="dp-modal-overlay">
          <div className="dp-modal-card">
            <div className="dp-modal-header">
              <h3>{editingUser ? "Edit Akun Pengguna" : "Buat Akun Baru"}</h3>
              <button className="dp-modal-close-btn" onClick={() => setIsModalOpen(false)}>×</button>
            </div>
            <form onSubmit={handleSubmit}>
              <div className="dp-form-body">
                <div className="dp-form-group">
                  <label>Nama Lengkap *</label>
                  <input
                    type="text"
                    required
                    value={formName}
                    onChange={(e) => setFormName(e.target.value)}
                    placeholder="Masukkan nama lengkap..."
                  />
                </div>

                <div className="dp-form-row">
                  <div className="dp-form-group">
                    <label>Email *</label>
                    <input
                      type="email"
                      required
                      value={formEmail}
                      onChange={(e) => setFormEmail(e.target.value)}
                      placeholder="user@domain.com"
                    />
                  </div>
                  <div className="dp-form-group" style={{ width: "100%" }}>
                    <label style={{ display: "block", marginBottom: "8px", fontWeight: "600" }}>Hak Akses / Peran *</label>
                    <div style={{ display: "flex", flexWrap: "wrap", gap: "16px", backgroundColor: "#F9FAFB", padding: "12px", borderRadius: "8px", border: "1px solid #E5E7EB" }}>
                      {/* Checkbox Admin */}
                      <label style={{ display: "flex", alignItems: "center", gap: "8px", cursor: "pointer", fontSize: "13px", fontWeight: "500", color: "#374151" }}>
                        <input
                          type="checkbox"
                          checked={formRole.split(",").map(r => r.trim()).includes("admin")}
                          onChange={(e) => {
                            if (e.target.checked) {
                              setFormRole("admin");
                            } else {
                              setFormRole("");
                            }
                          }}
                          style={{ cursor: "pointer", width: "16px", height: "16px" }}
                        />
                        🛡️ Administrator
                      </label>

                      {/* Checkbox Pengurus Cabang */}
                      <label style={{ display: "flex", alignItems: "center", gap: "8px", cursor: "pointer", fontSize: "13px", fontWeight: "500", color: "#374151" }}>
                        <input
                          type="checkbox"
                          checked={formRole.split(",").map(r => r.trim()).includes("Pengurus") || formRole.split(",").map(r => r.trim()).includes("pengurus_cabang")}
                          onChange={(e) => {
                            let roles = formRole.split(",").map(r => r.trim()).filter(r => r && r !== "admin");
                            const key = "Pengurus";
                            if (e.target.checked) {
                              if (!roles.includes(key)) roles.push(key);
                            } else {
                              roles = roles.filter(r => r !== key && r !== "pengurus_cabang");
                            }
                            setFormRole(roles.join(", "));
                          }}
                          style={{ cursor: "pointer", width: "16px", height: "16px" }}
                        />
                        🏛️ Pengurus Cabang
                      </label>

                      {/* Checkbox Pelatih */}
                      <label style={{ display: "flex", alignItems: "center", gap: "8px", cursor: "pointer", fontSize: "13px", fontWeight: "500", color: "#374151" }}>
                        <input
                          type="checkbox"
                          checked={formRole.split(",").map(r => r.trim()).includes("Pelatih") || formRole.split(",").map(r => r.trim()).includes("pelatih")}
                          onChange={(e) => {
                            let roles = formRole.split(",").map(r => r.trim()).filter(r => r && r !== "admin");
                            const key = "Pelatih";
                            if (e.target.checked) {
                              if (!roles.includes(key)) roles.push(key);
                            } else {
                              roles = roles.filter(r => r !== key && r !== "pelatih");
                            }
                            setFormRole(roles.join(", "));
                          }}
                          style={{ cursor: "pointer", width: "16px", height: "16px" }}
                        />
                        🥋 Pelatih Dojo
                      </label>

                      {/* Checkbox Orang Tua */}
                      <label style={{ display: "flex", alignItems: "center", gap: "8px", cursor: "pointer", fontSize: "13px", fontWeight: "500", color: "#374151" }}>
                        <input
                          type="checkbox"
                          checked={formRole.split(",").map(r => r.trim()).includes("Orang Tua") || formRole.split(",").map(r => r.trim()).includes("orang_tua")}
                          onChange={(e) => {
                            let roles = formRole.split(",").map(r => r.trim()).filter(r => r && r !== "admin");
                            const key = "Orang Tua";
                            if (e.target.checked) {
                              if (!roles.includes(key)) roles.push(key);
                            } else {
                              roles = roles.filter(r => r !== key && r !== "orang_tua");
                            }
                            setFormRole(roles.join(", "));
                          }}
                          style={{ cursor: "pointer", width: "16px", height: "16px" }}
                        />
                        👨‍👩‍👧 Orang Tua Atlet
                      </label>
                    </div>
                  </div>
                </div>

                <div className="dp-form-group">
                  <label>
                    Kata Sandi {editingUser ? "(Kosongkan jika tidak ingin diubah)" : "*"}
                  </label>
                  <input
                    type="password"
                    required={!editingUser}
                    value={formPassword}
                    onChange={(e) => setFormPassword(e.target.value)}
                    placeholder={editingUser ? "Masukkan sandi baru jika ingin disetel ulang..." : "Masukkan sandi login..."}
                  />
                </div>
              </div>
              <div className="dp-modal-footer">
                <button type="button" className="dp-secondary-btn" onClick={() => setIsModalOpen(false)}>Batal</button>
                <button type="submit" className="dp-primary-btn">Simpan Akun</button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};

export default UserManagementView;
