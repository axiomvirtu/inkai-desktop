import React, { useState, useEffect } from "react";
import type { CoachModel, DojoModel } from "../types";

interface CoachModalProps {
  isOpen: boolean;
  onClose: () => void;
  initialData: CoachModel | null;
  onSave: (data: any) => void;
  isSaving: boolean;
  dojos: DojoModel[];
}

export default function CoachModal({
  isOpen,
  onClose,
  initialData,
  onSave,
  isSaving,
  dojos,
}: CoachModalProps) {
  const [coachFormName, setCoachFormName] = useState("");
  const [coachFormDojo, setCoachFormDojo] = useState("");
  const [coachFormSabuk, setCoachFormSabuk] = useState("Coklat");
  const [coachFormNoHp, setCoachFormNoHp] = useState("");
  const [coachFormStatus, setCoachFormStatus] = useState("Aktif");

  useEffect(() => {
    if (isOpen) {
      if (initialData) {
        setCoachFormName(initialData.name || "");
        setCoachFormDojo(initialData.dojo || (dojos.length > 0 ? dojos[0].name : ""));
        setCoachFormSabuk(initialData.sabuk || "Coklat");
        setCoachFormNoHp(initialData.noHp || "");
        setCoachFormStatus(initialData.status || "Aktif");
      } else {
        setCoachFormName("");
        setCoachFormDojo(dojos.length > 0 ? dojos[0].name : "");
        setCoachFormSabuk("Coklat");
        setCoachFormNoHp("");
        setCoachFormStatus("Aktif");
      }
    }
  }, [isOpen, initialData, dojos]);

  if (!isOpen) return null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onSave({
      name: coachFormName,
      dojo: coachFormDojo,
      sabuk: coachFormSabuk,
      noHp: coachFormNoHp,
      status: coachFormStatus,
    });
  };

  return (
    <div className="dp-modal-overlay">
      <div className="dp-modal-card">
        <div className="dp-modal-header">
          <h3>{initialData ? "Edit Data Pelatih" : "Tambah Pelatih Baru"}</h3>
          <button type="button" className="dp-modal-close-btn" onClick={onClose}>×</button>
        </div>
        <form onSubmit={handleSubmit}>
          <div className="dp-form-body">
            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>Nama Lengkap Pelatih *</label>
                <input
                  type="text"
                  required
                  value={coachFormName}
                  onChange={(e) => setCoachFormName(e.target.value)}
                  placeholder="Masukkan nama pelatih..."
                />
              </div>
              <div className="dp-form-group">
                <label>Pilih Dojo Homebase *</label>
                <select value={coachFormDojo} onChange={(e) => setCoachFormDojo(e.target.value)}>
                  {dojos.map((d) => (
                    <option key={d.id} value={d.name}>{d.name}</option>
                  ))}
                </select>
              </div>
            </div>

            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>Tingkatan Sabuk *</label>
                <select value={coachFormSabuk} onChange={(e) => setCoachFormSabuk(e.target.value)}>
                  <option value="Coklat">Coklat (Kyu 3)</option>
                  <option value="Hitam (Dan 1)">Hitam (Dan 1)</option>
                  <option value="Hitam (Dan 2)">Hitam (Dan 2)</option>
                  <option value="Hitam (Dan 3)">Hitam (Dan 3)</option>
                  <option value="Hitam (Dan 4)">Hitam (Dan 4)</option>
                  <option value="Hitam (Dan 5)">Hitam (Dan 5)</option>
                </select>
              </div>
              <div className="dp-form-group">
                <label>No. HP / WhatsApp</label>
                <input
                  type="text"
                  value={coachFormNoHp}
                  onChange={(e) => setCoachFormNoHp(e.target.value)}
                  placeholder="08xxxxxxxxxx"
                />
              </div>
            </div>

            <div className="dp-form-group">
              <label>Status Pelatih *</label>
              <select value={coachFormStatus} onChange={(e) => setCoachFormStatus(e.target.value)}>
                <option value="Aktif">Aktif</option>
                <option value="Non-Aktif">Non-Aktif</option>
              </select>
            </div>
          </div>
          <div className="dp-modal-footer">
            <button type="button" className="dp-secondary-btn" onClick={onClose}>Batal</button>
            <button type="submit" className="dp-primary-btn" disabled={isSaving}>
              {isSaving ? "Menyimpan..." : "Simpan Pelatih"}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
