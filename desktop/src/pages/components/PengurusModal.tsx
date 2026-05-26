import React, { useState, useEffect } from "react";
import type { PengurusModel } from "../types";

interface PengurusModalProps {
  isOpen: boolean;
  onClose: () => void;
  initialData: PengurusModel | null;
  onSave: (data: any) => void;
  isSaving: boolean;
}

export default function PengurusModal({
  isOpen,
  onClose,
  initialData,
  onSave,
  isSaving,
}: PengurusModalProps) {
  const [pengurusFormName, setPengurusFormName] = useState("");
  const [pengurusFormRole, setPengurusFormRole] = useState("Staff");

  useEffect(() => {
    if (isOpen) {
      if (initialData) {
        setPengurusFormName(initialData.name || "");
        setPengurusFormRole(initialData.role || "Staff");
      } else {
        setPengurusFormName("");
        setPengurusFormRole("Staff");
      }
    }
  }, [isOpen, initialData]);

  if (!isOpen) return null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onSave({
      name: pengurusFormName,
      role: pengurusFormRole,
    });
  };

  return (
    <div className="dp-modal-overlay">
      <div className="dp-modal-card">
        <div className="dp-modal-header">
          <h3>{initialData ? "Edit Anggota Pengurus" : "Tambah Pengurus Baru"}</h3>
          <button type="button" className="dp-modal-close-btn" onClick={onClose}>×</button>
        </div>
        <form onSubmit={handleSubmit}>
          <div className="dp-form-body">
            <div className="dp-form-group">
              <label>Nama Lengkap Pengurus *</label>
              <input
                type="text"
                required
                value={pengurusFormName}
                onChange={(e) => setPengurusFormName(e.target.value)}
                placeholder="Masukkan nama pengurus..."
              />
            </div>
            <div className="dp-form-group">
              <label>Jabatan Utama *</label>
              <input
                type="text"
                required
                value={pengurusFormRole}
                onChange={(e) => setPengurusFormRole(e.target.value)}
                placeholder="Contoh: Sekretaris Umum Cabang..."
              />
            </div>
          </div>
          <div className="dp-modal-footer">
            <button type="button" className="dp-secondary-btn" onClick={onClose}>Batal</button>
            <button type="submit" className="dp-primary-btn" disabled={isSaving}>
              {isSaving ? "Menyimpan..." : "Simpan Pengurus"}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
