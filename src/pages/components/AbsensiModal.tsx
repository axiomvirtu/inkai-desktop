import React, { useState, useEffect } from "react";
import type { AthleteModel, ScheduleModel } from "../types";

interface AbsensiModalProps {
  isOpen: boolean;
  onClose: () => void;
  schedule: ScheduleModel | null;
  athletes: AthleteModel[];
  onSave: (checklist: { [key: string]: boolean }, scheduleId: string, scheduleTitle: string) => void;
  isSaving: boolean;
}

export default function AbsensiModal({
  isOpen,
  onClose,
  schedule,
  athletes,
  onSave,
  isSaving,
}: AbsensiModalProps) {
  const [absensiChecklist, setAbsensiChecklist] = useState<{ [key: string]: boolean }>({});

  useEffect(() => {
    if (isOpen && schedule) {
      const initialChecklist = schedule.checklist ? { ...schedule.checklist } : {};
      setAbsensiChecklist(initialChecklist);
    } else {
      setAbsensiChecklist({});
    }
  }, [isOpen, schedule]);

  if (!isOpen || !schedule) return null;

  const handleSave = () => {
    onSave(absensiChecklist, schedule.id, schedule.title);
  };

  const filteredAthletes = athletes.filter((a) => a.dojo === schedule.dojo);

  return (
    <div className="dp-modal-overlay">
      <div className="dp-modal-card sm">
        <div className="dp-modal-header">
          <div>
            <h3>Absensi Kehadiran</h3>
            <p style={{ fontSize: "11px", color: "#636E72", margin: "4px 0 0 0" }}>{schedule.title}</p>
          </div>
          <button type="button" className="dp-modal-close-btn" onClick={onClose}>×</button>
        </div>
        <div className="dp-form-body">
          <div className="dp-absensi-list">
            {filteredAthletes.map((ath) => (
              <div key={ath.id} className="dp-absensi-row-item" style={{ display: "flex", justifyContent: "space-between", padding: "8px 0" }}>
                <span className="ath-name">{ath.name}</span>
                <input
                  type="checkbox"
                  checked={!!absensiChecklist[ath.id]}
                  onChange={(e) =>
                    setAbsensiChecklist((prev) => ({
                      ...prev,
                      [ath.id]: e.target.checked,
                    }))
                  }
                />
              </div>
            ))}
            {filteredAthletes.length === 0 && (
              <p style={{ textAlign: "center", padding: "20px 0", color: "#B2BEC3", fontSize: "12px" }}>
                Tidak ada atlet terdaftar di dojo ini.
              </p>
            )}
          </div>
        </div>
        <div className="dp-modal-footer">
          <button type="button" className="dp-secondary-btn" onClick={onClose}>Batal</button>
          <button type="button" className="dp-primary-btn" onClick={handleSave} disabled={isSaving}>
            {isSaving ? "Menyimpan..." : "Simpan Kehadiran"}
          </button>
        </div>
      </div>
    </div>
  );
}
