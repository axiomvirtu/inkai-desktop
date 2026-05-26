import React, { useState, useEffect } from "react";
import type { ScheduleModel, DojoModel, CoachModel } from "../types";

interface ScheduleModalProps {
  isOpen: boolean;
  onClose: () => void;
  initialData: ScheduleModel | null;
  onSave: (data: any) => void;
  isSaving: boolean;
  dojos: DojoModel[];
  coaches: CoachModel[];
}

export default function ScheduleModal({
  isOpen,
  onClose,
  initialData,
  onSave,
  isSaving,
  dojos,
  coaches,
}: ScheduleModalProps) {
  const [scheduleFormTitle, setScheduleFormTitle] = useState("");
  const [scheduleFormDojo, setScheduleFormDojo] = useState("");
  const [scheduleFormDate, setScheduleFormDate] = useState("");
  const [scheduleFormJam, setScheduleFormJam] = useState("");
  const [scheduleFormPelatih, setScheduleFormPelatih] = useState("");
  const [scheduleFormType, setScheduleFormType] = useState<"Latihan" | "Ujian" | "Kejuaraan">("Latihan");
  const [scheduleFormDesc, setScheduleFormDesc] = useState("");

  useEffect(() => {
    if (isOpen) {
      if (initialData) {
        setScheduleFormTitle(initialData.title || "");
        setScheduleFormDojo(initialData.dojo || (dojos.length > 0 ? dojos[0].name : ""));
        setScheduleFormDate(initialData.date || "");
        setScheduleFormJam(initialData.jam || "");
        setScheduleFormPelatih(initialData.pelatih || (coaches.length > 0 ? coaches[0].name : ""));
        setScheduleFormType(initialData.type || "Latihan");
        setScheduleFormDesc(initialData.desc || "");
      } else {
        const today = new Date().toISOString().split("T")[0];
        setScheduleFormTitle("");
        setScheduleFormDojo(dojos.length > 0 ? dojos[0].name : "");
        setScheduleFormDate(today);
        setScheduleFormJam("15:30 - 17:30");
        setScheduleFormPelatih(coaches.length > 0 ? coaches[0].name : "");
        setScheduleFormType("Latihan");
        setScheduleFormDesc("");
      }
    }
  }, [isOpen, initialData, dojos, coaches]);

  if (!isOpen) return null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onSave({
      title: scheduleFormTitle,
      dojo: scheduleFormDojo,
      date: scheduleFormDate,
      time: scheduleFormJam,
      pelatih: scheduleFormPelatih,
      type: scheduleFormType,
      desc: scheduleFormDesc,
      status: "Mendatang",
    });
  };

  return (
    <div className="dp-modal-overlay">
      <div className="dp-modal-card">
        <div className="dp-modal-header">
          <h3>{initialData ? "Edit Jadwal" : "Tambah Jadwal Baru"}</h3>
          <button type="button" className="dp-modal-close-btn" onClick={onClose}>×</button>
        </div>
        <form onSubmit={handleSubmit}>
          <div className="dp-form-body">
            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>Nama Sesi Latihan / Agenda *</label>
                <input
                  type="text"
                  required
                  value={scheduleFormTitle}
                  onChange={(e) => setScheduleFormTitle(e.target.value)}
                  placeholder="Contoh: Latihan Taktis Kumite..."
                />
              </div>
              <div className="dp-form-group">
                <label>Kategori Agenda *</label>
                <select value={scheduleFormType} onChange={(e) => setScheduleFormType(e.target.value as any)}>
                  <option value="Latihan">Latihan</option>
                  <option value="Ujian">Ujian Sabuk</option>
                  <option value="Kejuaraan">Kejuaraan/Event</option>
                </select>
              </div>
            </div>

            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>Pilih Dojo Tempat Latihan *</label>
                <select value={scheduleFormDojo} onChange={(e) => setScheduleFormDojo(e.target.value)}>
                  {dojos.map((d) => (
                    <option key={d.id} value={d.name}>{d.name}</option>
                  ))}
                </select>
              </div>
              <div className="dp-form-group">
                <label>Tanggal Pelaksanaan *</label>
                <input
                  type="date"
                  required
                  value={scheduleFormDate}
                  onChange={(e) => setScheduleFormDate(e.target.value)}
                />
              </div>
            </div>

            <div className="dp-form-row">
              <div className="dp-form-group">
                <label>Waktu / Jam *</label>
                <input
                  type="text"
                  required
                  value={scheduleFormJam}
                  onChange={(e) => setScheduleFormJam(e.target.value)}
                  placeholder="Contoh: 15:30 - 17:30"
                />
              </div>
              <div className="dp-form-group">
                <label>Pelatih Utama *</label>
                <select value={scheduleFormPelatih} onChange={(e) => setScheduleFormPelatih(e.target.value)}>
                  {coaches.map((c) => (
                    <option key={c.id} value={c.name}>{c.name}</option>
                  ))}
                </select>
              </div>
            </div>

            <div className="dp-form-group">
              <label>Deskripsi / Catatan Tambahan</label>
              <textarea
                rows={3}
                value={scheduleFormDesc}
                onChange={(e) => setScheduleFormDesc(e.target.value)}
                placeholder="Materi latihan atau kelengkapan wajib..."
              />
            </div>
          </div>
          <div className="dp-modal-footer">
            <button type="button" className="dp-secondary-btn" onClick={onClose}>Batal</button>
            <button type="submit" className="dp-primary-btn" disabled={isSaving}>
              {isSaving ? "Menyimpan..." : "Simpan Agenda"}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
