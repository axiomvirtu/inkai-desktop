import React, { useState, useEffect } from "react";
import type { AthleteModel, DojoModel, CoachModel } from "../types";

interface AthleteModalProps {
  isOpen: boolean;
  onClose: () => void;
  initialData: AthleteModel | null;
  onSave: (data: {
    name: string;
    dojo: string;
    sabuk: string;
    pelatih: string;
    status: string;
    email: string;
    noHp: string;
    alamat: string;
  }) => void;
  isSaving: boolean;
  dojos: DojoModel[];
  coaches: CoachModel[];
}

export default function AthleteModal({
  isOpen,
  onClose,
  initialData,
  onSave,
  isSaving,
  dojos,
  coaches,
}: AthleteModalProps) {
  const [athleteFormName, setAthleteFormName] = useState("");
  const [athleteFormDojo, setAthleteFormDojo] = useState("");
  const [athleteFormSabuk, setAthleteFormSabuk] = useState("Putih");
  const [athleteFormPelatih, setAthleteFormPelatih] = useState("");
  const [athleteFormStatus, setAthleteFormStatus] = useState("Aktif");
  const [athleteFormEmail, setAthleteFormEmail] = useState("");
  const [athleteFormNoHp, setAthleteFormNoHp] = useState("");
  const [athleteFormAlamat, setAthleteFormAlamat] = useState("");

  useEffect(() => {
    if (isOpen) {
      if (initialData) {
        setAthleteFormName(initialData.name || "");
        setAthleteFormDojo(initialData.dojo || (dojos.length > 0 ? dojos[0].name : ""));
        setAthleteFormSabuk(initialData.sabuk || "Putih");
        setAthleteFormPelatih(initialData.pelatih || (coaches.length > 0 ? coaches[0].name : ""));
        setAthleteFormStatus(initialData.status || "Aktif");
        setAthleteFormEmail(initialData.profile?.email || "");
        setAthleteFormNoHp(initialData.profile?.noHp || "");
        setAthleteFormAlamat(initialData.profile?.alamat || "");
      } else {
        setAthleteFormName("");
        setAthleteFormDojo(dojos.length > 0 ? dojos[0].name : "");
        setAthleteFormSabuk("Putih");
        setAthleteFormPelatih(coaches.length > 0 ? coaches[0].name : "");
        setAthleteFormStatus("Aktif");
        setAthleteFormEmail("");
        setAthleteFormNoHp("");
        setAthleteFormAlamat("");
      }
    }
  }, [isOpen, initialData, dojos, coaches]);

  if (!isOpen) return null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onSave({
      name: athleteFormName,
      dojo: athleteFormDojo,
      sabuk: athleteFormSabuk,
      pelatih: athleteFormPelatih,
      status: athleteFormStatus,
      email: athleteFormEmail,
      noHp: athleteFormNoHp,
      alamat: athleteFormAlamat,
    });
  };

  return (
    <div className="dp-modal-overlay">
      <div className="dp-modal-card">
        <div className="dp-modal-header">
          <h3>{initialData ? "Edit Data Atlet" : "Tambah Atlet Baru"}</h3>
          <button type="button" className="dp-modal-close-btn" onClick={onClose}>×</button>
        </div>
        <form onSubmit={handleSubmit}>
          <div className="dp-form-body">
            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>Nama Lengkap Atlet *</label>
                <input
                  type="text"
                  required
                  value={athleteFormName}
                  onChange={(e) => setAthleteFormName(e.target.value)}
                  placeholder="Masukkan nama atlet..."
                />
              </div>
              <div className="dp-form-group">
                <label>Pilih Dojo *</label>
                <select value={athleteFormDojo} onChange={(e) => setAthleteFormDojo(e.target.value)}>
                  {dojos.map((d) => (
                    <option key={d.id} value={d.name}>{d.name}</option>
                  ))}
                </select>
              </div>
            </div>

            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>Tingkatan Sabuk *</label>
                <select value={athleteFormSabuk} onChange={(e) => setAthleteFormSabuk(e.target.value)}>
                  <option value="Putih">Putih (Kyu 8)</option>
                  <option value="Kuning">Kuning (Kyu 7)</option>
                  <option value="Hijau">Hijau (Kyu 5)</option>
                  <option value="Biru">Biru (Kyu 4)</option>
                  <option value="Coklat">Coklat (Kyu 3)</option>
                  <option value="Hitam">Hitam (Dan 1)</option>
                </select>
              </div>
              <div className="dp-form-group">
                <label>Pelatih Utama *</label>
                <select value={athleteFormPelatih} onChange={(e) => setAthleteFormPelatih(e.target.value)}>
                  {coaches.map((c) => (
                    <option key={c.id} value={c.name}>{c.name}</option>
                  ))}
                </select>
              </div>
            </div>

            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>No. HP / WhatsApp</label>
                <input
                  type="text"
                  value={athleteFormNoHp}
                  onChange={(e) => setAthleteFormNoHp(e.target.value)}
                  placeholder="08xxxxxxxxxx"
                />
              </div>
              <div className="dp-form-group">
                <label>Email Terdaftar</label>
                <input
                  type="email"
                  value={athleteFormEmail}
                  onChange={(e) => setAthleteFormEmail(e.target.value)}
                  placeholder="atlet@domain.com"
                />
              </div>
            </div>

            <div className="dp-form-group">
              <label>Alamat Rumah Lengkap</label>
              <textarea
                rows={3}
                value={athleteFormAlamat}
                onChange={(e) => setAthleteFormAlamat(e.target.value)}
                placeholder="Tulis alamat rumah..."
              />
            </div>
          </div>
          <div className="dp-modal-footer">
            <button type="button" className="dp-secondary-btn" onClick={onClose}>Batal</button>
            <button type="submit" className="dp-primary-btn" disabled={isSaving}>
              {isSaving ? "Menyimpan..." : "Simpan Data"}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
