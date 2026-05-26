import React, { useState } from "react";
import type { ScheduleModel } from "../types";

interface JadwalViewProps {
  schedules: ScheduleModel[];
  onEdit: (schedule: ScheduleModel) => void;
  onDelete: (id: string) => void;
  openAbsensi: (sch: ScheduleModel, e: React.MouseEvent) => void;
}

export const JadwalView: React.FC<JadwalViewProps> = ({
  schedules,
  onEdit,
  onDelete,
  openAbsensi,
}) => {
  const [calendarMonth, setCalendarMonth] = useState(4); // Mei (0-indexed: 4)
  const [calendarYear, setCalendarYear] = useState(2026);
  const [selectedDate, setSelectedDate] = useState("2026-05-20");
  const [filterType, setFilterType] = useState<string>("Semua");

  const monthNames = [
    "Januari", "Februari", "Maret", "April", "Mei", "Juni",
    "Juli", "Agustus", "September", "Oktober", "November", "Desember"
  ];

  // Calculate calendar days
  const getDaysInMonth = (month: number, year: number) => {
    return new Date(year, month + 1, 0).getDate();
  };

  const getFirstDayOfMonth = (month: number, year: number) => {
    // 0 = Sunday, 1 = Monday, etc.
    return new Date(year, month, 1).getDay();
  };

  const daysInMonth = getDaysInMonth(calendarMonth, calendarYear);
  const firstDayIndex = getFirstDayOfMonth(calendarMonth, calendarYear);

  const prevMonth = () => {
    if (calendarMonth === 0) {
      setCalendarMonth(11);
      setCalendarYear((y) => y - 1);
    } else {
      setCalendarMonth((m) => m - 1);
    }
  };

  const nextMonth = () => {
    if (calendarMonth === 11) {
      setCalendarMonth(0);
      setCalendarYear((y) => y + 1);
    } else {
      setCalendarMonth((m) => m + 1);
    }
  };

  // Find upcoming event for Countdown
  const now = new Date("2026-05-20");
  const upcomingEvent = [...schedules]
    .filter((s) => new Date(s.date) >= now)
    .sort((a, b) => new Date(a.date).getTime() - new Date(b.date).getTime())[0];

  let daysRemaining = 0;
  if (upcomingEvent) {
    const diffTime = new Date(upcomingEvent.date).getTime() - now.getTime();
    daysRemaining = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  // Generate calendar days
  const calendarCells = [];
  // Empty slots before 1st of month
  for (let i = 0; i < firstDayIndex; i++) {
    calendarCells.push(<div key={`empty-${i}`} className="dp-calendar-day empty"></div>);
  }
  // Days of the month
  for (let day = 1; day <= daysInMonth; day++) {
    const dayStr = day < 10 ? `0${day}` : `${day}`;
    const monthStr = calendarMonth + 1 < 10 ? `0${calendarMonth + 1}` : `${calendarMonth + 1}`;
    const fullDateStr = `${calendarYear}-${monthStr}-${dayStr}`;

    const isSelected = selectedDate === fullDateStr;
    const dayEvents = schedules.filter((s) => s.date === fullDateStr);

    calendarCells.push(
      <div
        key={`day-${day}`}
        className={`dp-calendar-day ${isSelected ? "selected" : ""}`}
        onClick={() => setSelectedDate(fullDateStr)}
      >
        <span className="day-number">{day}</span>
        {dayEvents.length > 0 && (
          <div className="day-dots">
            {dayEvents.map((evt) => {
              let dotColor = "#3498DB"; // Latihan -> Blue
              if (evt.type === "Ujian") dotColor = "#27AE60"; // Green
              if (evt.type === "Kejuaraan") dotColor = "#E67E22"; // Orange

              return (
                <span
                  key={evt.id}
                  className="event-dot"
                  style={{ backgroundColor: dotColor }}
                  title={evt.title}
                />
              );
            })}
          </div>
        )}
      </div>
    );
  }

  // Filter activities on selected date
  const filteredActivities = schedules.filter((sch) => {
    const matchesDate = sch.date === selectedDate;
    const matchesType = filterType === "Semua" || sch.type === filterType;
    return matchesDate && matchesType;
  });

  return (
    <div className="dp-feature-view">
      <div className="dp-view-header">
        <div>
          <h1 className="dp-view-title">Jadwal Agenda & Absensi Kehadiran</h1>
          <p className="dp-view-subtitle">Kalender kegiatan dojo, ujian sabuk, dan kejuaraan daerah.</p>
        </div>
      </div>

      {/* Countdown Banner */}
      {upcomingEvent && (
        <div
          className="dp-countdown-banner"
          style={{
            background: "linear-gradient(135deg, #9B1B1B, #E74C3C)",
            color: "#fff",
            borderRadius: "12px",
            padding: "20px",
            marginBottom: "24px",
            display: "flex",
            justifyContent: "space-between",
            alignItems: "center",
            boxShadow: "0 4px 15px rgba(155, 27, 27, 0.2)",
          }}
        >
          <div>
            <span
              style={{
                fontSize: "10px",
                fontWeight: "700",
                letterSpacing: "1px",
                backgroundColor: "rgba(255,255,255,0.2)",
                padding: "4px 8px",
                borderRadius: "4px",
                textTransform: "uppercase",
              }}
            >
              Agenda Terdekat
            </span>
            <h2 style={{ fontSize: "18px", fontWeight: "700", margin: "8px 0 4px 0" }}>{upcomingEvent.title}</h2>
            <p style={{ margin: 0, fontSize: "12.5px", opacity: 0.9 }}>
              📍 {upcomingEvent.dojo} • 🕒 {upcomingEvent.jam} ({upcomingEvent.hari}, {upcomingEvent.date})
            </p>
          </div>
          <div style={{ textAlign: "right" }}>
            <span style={{ fontSize: "28px", fontWeight: "800", display: "block" }}>
              {daysRemaining === 0 ? "HARI INI" : `${daysRemaining} Hari`}
            </span>
            <span style={{ fontSize: "11px", opacity: 0.8 }}>Masa Persiapan</span>
          </div>
        </div>
      )}

      {/* Split Calendar + Agenda */}
      <div className="dp-grid-row">
        <div className="dp-grid-col flex-3">
          <div className="dp-card">
            {/* Calendar Header */}
            <div
              className="dp-calendar-header"
              style={{
                display: "flex",
                justifyContent: "space-between",
                alignItems: "center",
                marginBottom: "20px",
              }}
            >
              <h3 className="dp-card-title">
                {monthNames[calendarMonth]} {calendarYear}
              </h3>
              <div style={{ display: "flex", gap: "8px" }}>
                <button
                  className="dp-secondary-btn mini"
                  onClick={prevMonth}
                  style={{ padding: "6px 10px", borderRadius: "6px" }}
                >
                  ◀
                </button>
                <button
                  className="dp-secondary-btn mini"
                  onClick={nextMonth}
                  style={{ padding: "6px 10px", borderRadius: "6px" }}
                >
                  ▶
                </button>
              </div>
            </div>

            {/* Week Days Name Row */}
            <div
              className="dp-calendar-weekdays"
              style={{
                display: "grid",
                gridTemplateColumns: "repeat(7, 1fr)",
                textAlign: "center",
                fontWeight: "700",
                fontSize: "11px",
                color: "#636E72",
                marginBottom: "10px",
              }}
            >
              <div>MIN</div>
              <div>SEN</div>
              <div>SEL</div>
              <div>RAB</div>
              <div>KAM</div>
              <div>JUM</div>
              <div>SAB</div>
            </div>

            {/* Calendar Grid cells */}
            <div
              className="dp-calendar-grid"
              style={{
                display: "grid",
                gridTemplateColumns: "repeat(7, 1fr)",
                gap: "8px",
              }}
            >
              {calendarCells}
            </div>
          </div>
        </div>

        {/* Selected Day Agenda List */}
        <div className="dp-grid-col flex-2">
          <div className="dp-card">
            <div className="dp-card-header-row" style={{ marginBottom: "16px" }}>
              <h3 className="dp-card-title">Agenda: {selectedDate}</h3>
            </div>

            {/* Category Filter Chips */}
            <div
              className="dp-category-chips"
              style={{
                display: "flex",
                gap: "8px",
                marginBottom: "16px",
                flexWrap: "wrap",
              }}
            >
              {["Semua", "Latihan", "Ujian", "Kejuaraan"].map((cat) => (
                <button
                  key={cat}
                  style={{
                    border: "1px solid #E5E7EB",
                    borderRadius: "20px",
                    padding: "4px 12px",
                    fontSize: "11px",
                    fontWeight: "600",
                    cursor: "pointer",
                    backgroundColor: filterType === cat ? "#9B1B1B" : "#fff",
                    color: filterType === cat ? "#fff" : "#636E72",
                  }}
                  onClick={() => setFilterType(cat)}
                >
                  {cat}
                </button>
              ))}
            </div>

            <div className="dp-activities-list" style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
              {filteredActivities.map((act) => (
                <div
                  key={act.id}
                  style={{
                    border: "1px solid #E5E7EB",
                    borderRadius: "8px",
                    padding: "12px",
                    backgroundColor: "#FAFBFB",
                  }}
                >
                  <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
                    <h4 style={{ margin: "0 0 4px 0", fontSize: "13px", fontWeight: "700" }}>{act.title}</h4>
                    <span
                      style={{
                        fontSize: "9px",
                        fontWeight: "700",
                        padding: "2px 6px",
                        borderRadius: "4px",
                        backgroundColor:
                          act.type === "Latihan" ? "#E3F2FD" : act.type === "Ujian" ? "#E8F5E9" : "#FFF3E0",
                        color: act.type === "Latihan" ? "#1976D2" : act.type === "Ujian" ? "#2E7D32" : "#E65100",
                      }}
                    >
                      {act.type}
                    </span>
                  </div>
                  <p style={{ margin: "2px 0", fontSize: "11.5px", color: "#636E72" }}>📍 Dojo: {act.dojo}</p>
                  <p style={{ margin: "2px 0", fontSize: "11.5px", color: "#636E72" }}>🕒 Jam: {act.jam}</p>
                  <p style={{ margin: "2px 0", fontSize: "11.5px", color: "#636E72" }}>👤 Pelatih: {act.pelatih}</p>
                  {act.desc && (
                    <p
                      style={{
                        margin: "8px 0 0 0",
                        fontSize: "11px",
                        color: "#95A5A6",
                        borderTop: "1px solid #eee",
                        paddingTop: "6px",
                      }}
                    >
                      {act.desc}
                    </p>
                  )}

                  <div
                    style={{
                      display: "flex",
                      justifyContent: "space-between",
                      marginTop: "12px",
                      borderTop: "1px solid #eee",
                      paddingTop: "10px",
                    }}
                  >
                    <div style={{ display: "flex", gap: "6px" }}>
                      <button
                        className="dp-primary-btn mini green"
                        onClick={(e) => openAbsensi(act, e)}
                        style={{ fontSize: "10px", padding: "4px 8px" }}
                      >
                        Absensi Kehadiran
                      </button>
                    </div>
                    <div style={{ display: "flex", gap: "4px" }}>
                      <button
                        className="dp-icon-btn edit"
                        onClick={() => onEdit(act)}
                        style={{ fontSize: "12px", padding: "4px" }}
                      >
                        ✏️
                      </button>
                      <button
                        className="dp-icon-btn delete"
                        onClick={() => onDelete(act.id)}
                        style={{ fontSize: "12px", padding: "4px" }}
                      >
                        🗑️
                      </button>
                    </div>
                  </div>
                </div>
              ))}

              {filteredActivities.length === 0 && (
                <p style={{ textAlign: "center", padding: "20px 0", color: "#B2BEC3", fontSize: "12px" }}>
                  Tidak ada agenda/kegiatan yang dijadwalkan pada hari ini.
                </p>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default JadwalView;
