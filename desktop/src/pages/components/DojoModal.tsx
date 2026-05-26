import React, { useState, useEffect } from "react";
import type { DojoModel } from "../types";

interface DojoModalProps {
  isOpen: boolean;
  onClose: () => void;
  initialData: DojoModel | null;
  onSave: (data: any) => void;
  isSaving: boolean;
}

export default function DojoModal({
  isOpen,
  onClose,
  initialData,
  onSave,
  isSaving,
}: DojoModalProps) {
  const [dojoFormName, setDojoFormName] = useState("");
  const [dojoFormKota, setDojoFormKota] = useState("Pasuruan");
  const [dojoFormProvinsi, setDojoFormProvinsi] = useState("Jawa Timur");
  const [dojoFormKetua, setDojoFormKetua] = useState("");
  const [dojoFormTelepon, setDojoFormTelepon] = useState("");
  const [dojoFormEmail, setDojoFormEmail] = useState("");

  useEffect(() => {
    if (isOpen) {
      if (initialData) {
        setDojoFormName(initialData.name || "");
        setDojoFormKota(initialData.kota || "Pasuruan");
        setDojoFormProvinsi(initialData.provinsi || "Jawa Timur");
        setDojoFormKetua(initialData.summary?.ketua || initialData.pengurus || "");
        setDojoFormTelepon(initialData.summary?.telepon || "");
        setDojoFormEmail(initialData.summary?.email || "");
      } else {
        setDojoFormName("");
        setDojoFormKota("Pasuruan");
        setDojoFormProvinsi("Jawa Timur");
        setDojoFormKetua("");
        setDojoFormTelepon("");
        setDojoFormEmail("");
      }
    }
  }, [isOpen, initialData]);

  if (!isOpen) return null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onSave({
      name: dojoFormName,
      kota: dojoFormKota,
      provinsi: dojoFormProvinsi,
      ketua: dojoFormKetua,
      telepon: dojoFormTelepon,
      email: dojoFormEmail,
    });
  };

  return (
    <div className="dp-modal-overlay">
      <div className="dp-modal-card">
        <div className="dp-modal-header">
          <h3>{initialData ? "Edit Dojo" : "Tambah Dojo Baru"}</h3>
          <button type="button" className="dp-modal-close-btn" onClick={onClose}>×</button>
        </div>
        <form onSubmit={handleSubmit}>
          <div className="dp-form-body">
            <div className="dp-form-group">
              <label>Nama Dojo *</label>
              <input
                type="text"
                required
                value={dojoFormName}
                onChange={(e) => setDojoFormName(e.target.value)}
                placeholder="Contoh: Dojo Bangil Sasana..."
              />
            </div>

            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>Kota / Wilayah *</label>
                <input
                  type="text"
                  required
                  value={dojoFormKota}
                  onChange={(e) => setDojoFormKota(e.target.value)}
                />
              </div>
              <div className="dp-form-group">
                <label>Ketua Dojo *</label>
                <input
                  type="text"
                  required
                  value={dojoFormKetua}
                  onChange={(e) => setDojoFormKetua(e.target.value)}
                  placeholder="Nama penanggungjawab/ketua..."
                />
              </div>
            </div>

            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>Telepon Dojo</label>
                <input
                  type="text"
                  value={dojoFormTelepon}
                  onChange={(e) => setDojoFormTelepon(e.target.value)}
                />
              </div>
              <div className="dp-form-group">
                <label>Email Resmi Dojo</label>
                <input
                  type="email"
                  value={dojoFormEmail}
                  onChange={(e) => setDojoFormEmail(e.target.value)}
                />
              </div>
            </div>
          </div>
          <div className="dp-modal-footer">
            <button type="button" className="dp-secondary-btn" onClick={onClose}>Batal</button>
            <button type="submit" className="dp-primary-btn" disabled={isSaving}>
              {isSaving ? "Menyimpan..." : "Simpan Dojo"}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
