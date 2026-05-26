import React, { useState, useEffect } from "react";
import { useNavigate, useParams } from "react-router-dom";
import DashboardSidebar from "./components/Sidebar";
import MainContent from "./components/MainContent";
import Header from "./components/Header";
import Footer from "./components/Footer";


import logoImage from "../assets/Logo.png";
import { apiUrl } from "../config";
import { useDashboardData } from "./hooks/useDashboardData";
import type { AthleteModel, DojoModel, ScheduleModel, CoachModel, PengurusModel, UserModel, NotificationModel } from "./types";
import { APP_VERSION } from "../version";
import "./DashboardPage.css";

interface DashboardPageProps {
  onLogout?: () => void;
  userRole?: string;
  userName?: string;
  userPosition?: string;
}

export default function DashboardPage({
  onLogout = () => {},
  userRole = "Pengurus",
  userName = "Sensei Kim Hariyono",
  userPosition = "Ketua Bidang Pembinaan Prestasi",
}: DashboardPageProps) {
  const navigate = useNavigate();
  const { menu } = useParams();
  const [activeMenu, setActiveMenu] = useState(menu || "dashboard");

  useEffect(() => {
    if (menu) setActiveMenu(menu);
  }, [menu]);

  const handleMenuChange = (menuId: string) => {
    setActiveMenu(menuId);
    navigate(`/${menuId}`);
  };

  const [activeRole, setActiveRole] = useState(userRole);

  // Pull database data & hooks
  const {
    athletes,
    setAthletes,
    dojos,
    setDojos,
    coaches,
    schedules,
    setSchedules,
    sessions,
    setSessions,
    payments,
    setPayments,
    notifications,
    pengurus,
    users,
    loading,
    error,
    createCoach,
    updateCoach,
    deleteCoach,
    createPengurus,
    updatePengurus,
    deletePengurus,
    createUser,
    updateUser,
    deleteUser,
  } = useDashboardData();

// Removed duplicate activeMenu and activeRole state declarations (handled by router)
  const [isCollapsed, setIsCollapsed] = useState(false);
  const [notificationMsg, setNotificationMsg] = useState<string | null>(null);

  // Hitung jumlah akun pending (is_active === 0)
  const pendingCount = users.filter((u) => (u as any).is_active === 0).length;

  // Notifikasi otomatis saat ada akun pending baru
  const prevPendingCount = React.useRef<number>(0);
  useEffect(() => {
    if (!loading && pendingCount > prevPendingCount.current) {
      triggerNotification(`🔔 Ada ${pendingCount} akun menunggu persetujuan di Manajemen User.`);
    }
    prevPendingCount.current = pendingCount;
  }, [pendingCount, loading]);

  // Auto-Update states
  const [updateInfo, setUpdateInfo] = useState<any>(null);
  const [showUpdateModal, setShowUpdateModal] = useState(false);

  useEffect(() => {
    // Cek pembaruan aplikasi
    fetch(apiUrl(`/api/uploads/version.json?t=${Date.now()}`))
      .then(res => {
        if (res.ok) return res.json();
        throw new Error("No update file");
      })
      .then(data => {
        if (data && data.latest_version && data.latest_version !== APP_VERSION) {
          setUpdateInfo(data);
          setShowUpdateModal(true);
        }
      })
      .catch(e => console.log("Update check skipped or not found", e.message));
  }, []);

  // Custom confirmation dialog state
  const [confirmDialog, setConfirmDialog] = useState<{
    isOpen: boolean;
    title: string;
    message: string;
    onConfirm: () => void;
  }>({
    isOpen: false,
    title: "",
    message: "",
    onConfirm: () => {},
  });

  const showConfirm = (title: string, message: string, onConfirm: () => void) => {
    setConfirmDialog({
      isOpen: true,
      title,
      message,
      onConfirm: () => {
        onConfirm();
        setConfirmDialog((prev) => ({ ...prev, isOpen: false }));
      },
    });
  };

  // Coach Form states
  const [isCoachModalOpen, setIsCoachModalOpen] = useState(false);
  const [editingCoach, setEditingCoach] = useState<CoachModel | null>(null);
  const [coachFormName, setCoachFormName] = useState("");
  const [coachFormDojo, setCoachFormDojo] = useState("Dojo GOR Sasana");
  const [coachFormSabuk, setCoachFormSabuk] = useState("Coklat");
  const [coachFormNoHp, setCoachFormNoHp] = useState("");
  const [coachFormStatus, setCoachFormStatus] = useState("Aktif");

  // Pengurus Form states
  const [isPengurusModalOpen, setIsPengurusModalOpen] = useState(false);
  const [editingPengurus, setEditingPengurus] = useState<PengurusModel | null>(null);
  const [pengurusFormName, setPengurusFormName] = useState("");
  const [pengurusFormRole, setPengurusFormRole] = useState("Staff");

  // Modal visibility states
  const [isAthleteModalOpen, setIsAthleteModalOpen] = useState(false);
  const [editingAthlete, setEditingAthlete] = useState<AthleteModel | null>(null);

  const [isDojoModalOpen, setIsDojoModalOpen] = useState(false);
  const [editingDojo, setEditingDojo] = useState<DojoModel | null>(null);

  const [isScheduleModalOpen, setIsScheduleModalOpen] = useState(false);
  const [editingSchedule, setEditingSchedule] = useState<ScheduleModel | null>(null);

  // Athlete Form fields
  const [athleteFormName, setAthleteFormName] = useState("");
  const [athleteFormDojo, setAthleteFormDojo] = useState("Dojo GOR Sasana");
  const [athleteFormSabuk, setAthleteFormSabuk] = useState("Putih");
  const [athleteFormPelatih, setAthleteFormPelatih] = useState("Senpai Bambang Wijaya");
  const [athleteFormStatus, setAthleteFormStatus] = useState("Aktif");
  const [athleteFormEmail, setAthleteFormEmail] = useState("");
  const [athleteFormNoHp, setAthleteFormNoHp] = useState("");
  const [athleteFormAlamat, setAthleteFormAlamat] = useState("");

  // Dojo Form fields
  const [dojoFormName, setDojoFormName] = useState("");
  const [dojoFormKota, setDojoFormKota] = useState("Pasuruan");
  const [dojoFormProvinsi, setDojoFormProvinsi] = useState("Jawa Timur");
  const [dojoFormKetua, setDojoFormKetua] = useState("");
  const [dojoFormTelepon, setDojoFormTelepon] = useState("");
  const [dojoFormEmail, setDojoFormEmail] = useState("");

  // Schedule Form fields
  const [scheduleFormTitle, setScheduleFormTitle] = useState("");
  const [scheduleFormDojo, setScheduleFormDojo] = useState("Dojo GOR Sasana");
  const [scheduleFormDate, setScheduleFormDate] = useState("2026-05-24");
  const [scheduleFormJam, setScheduleFormJam] = useState("15:30 - 17:30");
  const [scheduleFormPelatih, setScheduleFormPelatih] = useState("Senpai Bambang Wijaya");
  const [scheduleFormType, setScheduleFormType] = useState<"Latihan" | "Ujian" | "Kejuaraan">("Latihan");
  const [scheduleFormDesc, setScheduleFormDesc] = useState("");

  // Absensi Form fields
  const [isAbsensiModalOpen, setIsAbsensiModalOpen] = useState(false);
  const [absensiScheduleTitle, setAbsensiScheduleTitle] = useState("");
  const [absensiChecklist, setAbsensiChecklist] = useState<{ [key: string]: boolean }>({});

  const [currentDate, setCurrentDate] = useState("");

  useEffect(() => {
    const days = ["Minggu", "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"];
    const months = [
      "Januari", "Februari", "Maret", "April", "Mei", "Juni",
      "Juli", "Agustus", "September", "Oktober", "November", "Desember"
    ];
    const now = new Date();
    setCurrentDate(`${days[now.getDay()]}, ${now.getDate()} ${months[now.getMonth()]} ${now.getFullYear()}`);
  }, []);

  const triggerNotification = (msg: string) => {
    setNotificationMsg(msg);
    setTimeout(() => {
      setNotificationMsg(null);
    }, 4000);
  };

  const getSabukColor = (sabuk: string) => {
    switch (sabuk.toLowerCase()) {
      case "putih":
        return "#FFFFFF";
      case "kuning":
        return "#FFD700";
      case "hijau":
        return "#228B22";
      case "biru":
        return "#1E90FF";
      case "coklat":
        return "#8B4513";
      case "hitam":
        return "#000000";
      default:
        return "#808080";
    }
  };

  const getSabukLabel = (sabuk: string) => {
    switch (sabuk.toLowerCase()) {
      case "putih":
        return "Kyu 8";
      case "kuning":
        return "Kyu 7";
      case "hijau":
        return "Kyu 5";
      case "biru":
        return "Kyu 4";
      case "coklat":
        return "Kyu 3";
      case "hitam":
        return "Dan 1";
      default:
        return "Kyu -";
    }
  };

  // Athlete CRUD
  const openAthleteAdd = () => {
    setEditingAthlete(null);
    setAthleteFormName("");
    if (dojos.length > 0) setAthleteFormDojo(dojos[0].name);
    setAthleteFormSabuk("Putih");
    if (coaches.length > 0) setAthleteFormPelatih(coaches[0].name);
    setAthleteFormStatus("Aktif");
    setAthleteFormEmail("");
    setAthleteFormNoHp("");
    setAthleteFormAlamat("");
    setIsAthleteModalOpen(true);
  };

  const openAthleteEdit = (ath: AthleteModel) => {
    setEditingAthlete(ath);
    setAthleteFormName(ath.name);
    setAthleteFormDojo(ath.dojo);
    setAthleteFormSabuk(ath.sabuk);
    setAthleteFormPelatih(ath.pelatih);
    setAthleteFormStatus(ath.status);
    setAthleteFormEmail(ath.profile?.email || "");
    setAthleteFormNoHp(ath.profile?.noHp || "");
    setAthleteFormAlamat(ath.profile?.alamat || "");
    setIsAthleteModalOpen(true);
  };

  const saveAthlete = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!athleteFormName.trim()) return;

    const dojoId = dojos.find((d) => d.name === athleteFormDojo)?.id || "d1";

    if (editingAthlete) {
      const updatedAthlete: AthleteModel = {
        ...editingAthlete,
        name: athleteFormName,
        dojo: athleteFormDojo,
        sabuk: athleteFormSabuk,
        sabukLabel: getSabukLabel(athleteFormSabuk),
        sabukColor: getSabukColor(athleteFormSabuk),
        pelatih: athleteFormPelatih,
        status: athleteFormStatus,
        profile: {
          ...(editingAthlete.profile || {}),
          email: athleteFormEmail,
          noHp: athleteFormNoHp,
          alamat: athleteFormAlamat,
        },
      };

      try {
        const res = await fetch(apiUrl(`/api/athletes/${editingAthlete.id}`), {
          method: "PUT",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            id: editingAthlete.id,
            name: athleteFormName,
            nisp: athleteFormEmail,
            nik: "",
            gender: editingAthlete.profile?.jenisKelamin || "Laki-laki",
            birth_date: editingAthlete.profile?.tempatTanggalLahir?.split(",")[1]?.trim() || "",
            category: "",
            is_verified: 1,
            branch: athleteFormDojo,
            dojo_id: dojoId,
            sabuk: athleteFormSabuk,
            sabuk_label: getSabukLabel(athleteFormSabuk),
            sabuk_color: 4294967295,
            pelatih: athleteFormPelatih,
            avatar_url: editingAthlete.avatarUrl,
            status: athleteFormStatus,
            profile_json: JSON.stringify(updatedAthlete.profile),
          }),
        });
        if (res.ok) {
          setAthletes((prev) => prev.map((a) => (a.id === editingAthlete.id ? updatedAthlete : a)));
          triggerNotification(`Data Atlet ${athleteFormName} berhasil diperbarui!`);
        } else {
          triggerNotification("Gagal memperbarui data atlet di database.");
        }
      } catch (err) {
        console.error(err);
        triggerNotification("Kesalahan koneksi saat menyimpan perubahan atlet.");
      }
    } else {
      const newId = crypto.randomUUID();
      const initials = athleteFormName
        .split(" ")
        .map((n) => n[0])
        .join("")
        .slice(0, 2)
        .toUpperCase();

      const newAthlete: AthleteModel = {
        id: newId,
        name: athleteFormName,
        dojo: athleteFormDojo,
        sabuk: athleteFormSabuk,
        sabukLabel: getSabukLabel(athleteFormSabuk),
        sabukColor: getSabukColor(athleteFormSabuk),
        pelatih: athleteFormPelatih,
        tglMasuk: new Date().toISOString().split("T")[0],
        status: athleteFormStatus,
        avatarUrl: initials,
        profile: {
          tempatTanggalLahir: "Pasuruan, " + new Date().toLocaleDateString("id-ID"),
          jenisKelamin: "Laki-laki",
          golonganDarah: "O",
          alamat: athleteFormAlamat || "Pasuruan",
          email: athleteFormEmail || "-",
          noHp: athleteFormNoHp || "-",
          sekolah: "-",
          ayah: "-",
          ibu: "-",
          emailOrtu: "-",
          kontakDaruratNama: "-",
          kontakDaruratHubungan: "-",
          kontakDaruratHp: "-",
          alergi: "Tidak ada",
          riwayatCedera: "Tidak ada",
        },
      };

      try {
        const res = await fetch(apiUrl(`/api/athletes`), {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            id: newId,
            name: athleteFormName,
            nisp: athleteFormEmail,
            nik: "",
            gender: "Laki-laki",
            birth_date: "",
            category: "",
            is_verified: 1,
            branch: athleteFormDojo,
            dojo_id: dojoId,
            sabuk: athleteFormSabuk,
            sabuk_label: getSabukLabel(athleteFormSabuk),
            sabuk_color: 4294967295,
            pelatih: athleteFormPelatih,
            avatar_url: initials,
            status: athleteFormStatus,
            profile_json: JSON.stringify(newAthlete.profile),
          }),
        });
        if (res.ok) {
          setAthletes((prev) => [...prev, newAthlete]);
          triggerNotification(`Atlet Baru ${athleteFormName} berhasil ditambahkan!`);
        } else {
          triggerNotification("Gagal menambahkan atlet baru ke database.");
        }
      } catch (err) {
        console.error(err);
        triggerNotification("Kesalahan koneksi saat menyimpan atlet.");
      }
    }
    setIsAthleteModalOpen(false);
  };

  const deleteAthlete = async (id: string) => {
    const target = athletes.find((a) => a.id === id);
    if (!target) return;
    showConfirm("Hapus Atlet", `Apakah Anda yakin ingin menghapus atlet ${target.name}?`, async () => {
      try {
        const res = await fetch(apiUrl(`/api/athletes/${id}`), {
          method: "DELETE",
        });
        if (res.ok) {
          setAthletes((prev) => prev.filter((a) => a.id !== id));
          triggerNotification(`Data Atlet ${target.name} berhasil dihapus.`);
        } else {
          triggerNotification("Gagal menghapus atlet dari database.");
        }
      } catch (err) {
        console.error(err);
        triggerNotification("Kesalahan koneksi saat menghapus atlet.");
      }
    });
  };

  // Dojo CRUD
  const openDojoAdd = () => {
    setEditingDojo(null);
    setDojoFormName("");
    setDojoFormKota("Pasuruan");
    setDojoFormProvinsi("Jawa Timur");
    setDojoFormKetua("");
    setDojoFormTelepon("");
    setDojoFormEmail("");
    setIsDojoModalOpen(true);
  };

  const openDojoEdit = (doj: DojoModel) => {
    setEditingDojo(doj);
    setDojoFormName(doj.name);
    setDojoFormKota(doj.kota);
    setDojoFormProvinsi(doj.provinsi);
    setDojoFormKetua(doj.summary?.ketua || "");
    setDojoFormTelepon(doj.summary?.telepon || "");
    setDojoFormEmail(doj.summary?.email || "");
    setIsDojoModalOpen(true);
  };

  const saveDojo = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!dojoFormName.trim()) return;

    if (editingDojo) {
      const updatedDojo: DojoModel = {
        ...editingDojo,
        name: dojoFormName,
        kota: dojoFormKota,
        provinsi: dojoFormProvinsi,
        pengurus: dojoFormKetua,
        summary: {
          ...(editingDojo.summary || {}),
          ketua: dojoFormKetua,
          telepon: dojoFormTelepon,
          email: dojoFormEmail,
        },
      };

      try {
        const res = await fetch(apiUrl(`/api/dojos/${editingDojo.id}`), {
          method: "PUT",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            name: dojoFormName,
            branch: dojoFormKota,
            address: updatedDojo.summary?.alamat || "",
            provinsi: dojoFormProvinsi,
            pengurus: dojoFormKetua,
            status: editingDojo.status,
            image_url: editingDojo.imageUrl,
            summary_json: JSON.stringify(updatedDojo.summary),
          }),
        });
        if (res.ok) {
          setDojos((prev) => prev.map((d) => (d.id === editingDojo.id ? updatedDojo : d)));
          triggerNotification(`Dojo ${dojoFormName} berhasil diperbarui!`);
        } else {
          triggerNotification("Gagal memperbarui dojo di database.");
        }
      } catch (err) {
        console.error(err);
        triggerNotification("Kesalahan koneksi saat menyimpan perubahan dojo.");
      }
    } else {
      const newId = crypto.randomUUID();
      const newDojo: DojoModel = {
        id: newId,
        name: dojoFormName,
        kota: dojoFormKota,
        provinsi: dojoFormProvinsi,
        pengurus: dojoFormKetua,
        jumlahPelatih: 1,
        jumlahAtlet: 0,
        status: "Aktif",
        imageUrl: "gor",
        lokasiLabel: dojoFormKota,
        summary: {
          namaSingkat: dojoFormName,
          alamat: "Kab. Pasuruan",
          telepon: dojoFormTelepon || "-",
          email: dojoFormEmail || "-",
          tahunBerdiri: String(new Date().getFullYear()),
          ketua: dojoFormKetua || "-",
          sekretaris: "-",
          bendahara: "-",
          totalAtlet: 0,
          totalPelatih: 1,
          totalPengurus: 1,
          jadwalAktif: 2,
        },
      };

      try {
        const res = await fetch(apiUrl(`/api/dojos`), {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            id: newId,
            name: dojoFormName,
            branch: dojoFormKota,
            address: "Kab. Pasuruan",
            provinsi: dojoFormProvinsi,
            pengurus: dojoFormKetua,
            status: "Aktif",
            image_url: "gor",
            summary_json: JSON.stringify(newDojo.summary),
          }),
        });
        if (res.ok) {
          setDojos((prev) => [...prev, newDojo]);
          triggerNotification(`Dojo Baru ${dojoFormName} berhasil ditambahkan!`);
        } else {
          triggerNotification("Gagal menambahkan dojo ke database.");
        }
      } catch (err) {
        console.error(err);
        triggerNotification("Kesalahan koneksi saat menyimpan dojo.");
      }
    }
    setIsDojoModalOpen(false);
  };

  const deleteDojo = async (id: string) => {
    const target = dojos.find((d) => d.id === id);
    if (!target) return;
    showConfirm("Hapus Dojo", `Apakah Anda yakin ingin menghapus dojo ${target.name}?`, async () => {
      try {
        const res = await fetch(apiUrl(`/api/dojos/${id}`), {
          method: "DELETE",
        });
        if (res.ok) {
          setDojos((prev) => prev.filter((d) => d.id !== id));
          triggerNotification(`Dojo ${target.name} berhasil dihapus.`);
        } else {
          triggerNotification("Gagal menghapus dojo dari database.");
        }
      } catch (err) {
        console.error(err);
        triggerNotification("Kesalahan koneksi saat menghapus dojo.");
      }
    });
  };

  // Schedule CRUD
  const openScheduleEdit = (sch: ScheduleModel) => {
    setEditingSchedule(sch);
    setScheduleFormTitle(sch.title);
    setScheduleFormDojo(sch.dojo);
    setScheduleFormDate(sch.date);
    setScheduleFormJam(sch.jam);
    setScheduleFormPelatih(sch.pelatih);
    setScheduleFormType(sch.type);
    setScheduleFormDesc(sch.desc || "");
    setIsScheduleModalOpen(true);
  };

  const saveSchedule = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!scheduleFormTitle.trim()) return;

    const dayNames = ["Minggu", "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"];
    const eventDate = new Date(scheduleFormDate);
    const dayName = dayNames[eventDate.getDay()];
    const dojoId = dojos.find((d) => d.name === scheduleFormDojo)?.id || "";

    if (editingSchedule) {
      const updatedSch: ScheduleModel = {
        ...editingSchedule,
        title: scheduleFormTitle,
        dojo: scheduleFormDojo,
        date: scheduleFormDate,
        hari: dayName,
        jam: scheduleFormJam,
        pelatih: scheduleFormPelatih,
        type: scheduleFormType,
        desc: scheduleFormDesc,
      };

      try {
        const res = await fetch(apiUrl(`/api/schedules/${editingSchedule.id}`), {
          method: "PUT",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            title: scheduleFormTitle,
            location: scheduleFormDojo,
            time_label: scheduleFormJam,
            status: "Mendatang",
            event_type: scheduleFormType.toLowerCase(),
            start_datetime: `${scheduleFormDate}T${scheduleFormJam.split(" ")[0]}:00`,
            end_datetime: null,
            date_key: scheduleFormDate,
            attendance: JSON.stringify({ pelatih: scheduleFormPelatih, desc: scheduleFormDesc }),
            icon_color: 0,
            dojo_id: dojoId,
          }),
        });
        if (res.ok) {
          setSchedules((prev) => prev.map((s) => (s.id === editingSchedule.id ? updatedSch : s)));
          triggerNotification(`Jadwal "${scheduleFormTitle}" berhasil diperbarui!`);
        } else {
          triggerNotification("Gagal memperbarui jadwal di database.");
        }
      } catch (err) {
        console.error(err);
        triggerNotification("Kesalahan koneksi saat menyimpan perubahan jadwal.");
      }
    } else {
      const newId = crypto.randomUUID();
      const newSch: ScheduleModel = {
        id: newId,
        title: scheduleFormTitle,
        dojo: scheduleFormDojo,
        date: scheduleFormDate,
        hari: dayName,
        jam: scheduleFormJam,
        pelatih: scheduleFormPelatih,
        type: scheduleFormType,
        desc: scheduleFormDesc,
      };

      try {
        const res = await fetch(apiUrl(`/api/schedules`), {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            id: newId,
            title: scheduleFormTitle,
            location: scheduleFormDojo,
            time_label: scheduleFormJam,
            status: "Mendatang",
            event_type: scheduleFormType.toLowerCase(),
            start_datetime: `${scheduleFormDate}T${scheduleFormJam.split(" ")[0]}:00`,
            end_datetime: null,
            date_key: scheduleFormDate,
            attendance: JSON.stringify({ pelatih: scheduleFormPelatih, desc: scheduleFormDesc }),
            icon_color: 0,
            dojo_id: dojoId,
          }),
        });
        if (res.ok) {
          setSchedules((prev) => [...prev, newSch]);
          triggerNotification(`Jadwal Baru "${scheduleFormTitle}" berhasil dibuat!`);
        } else {
          triggerNotification("Gagal menambahkan jadwal ke database.");
        }
      } catch (err) {
        console.error(err);
        triggerNotification("Kesalahan koneksi saat menyimpan jadwal.");
      }
    }
    setIsScheduleModalOpen(false);
  };

  const deleteSchedule = async (id: string) => {
    const target = schedules.find((s) => s.id === id);
    if (!target) return;
    showConfirm("Hapus Jadwal", `Apakah Anda yakin ingin menghapus jadwal "${target.title}"?`, async () => {
      try {
        const res = await fetch(apiUrl(`/api/schedules/${id}`), {
          method: "DELETE",
        });
        if (res.ok) {
          setSchedules((prev) => prev.filter((s) => s.id !== id));
          triggerNotification(`Jadwal "${target.title}" berhasil dihapus.`);
        } else {
          triggerNotification("Gagal menghapus jadwal dari database.");
        }
      } catch (err) {
        console.error(err);
        triggerNotification("Kesalahan koneksi saat menghapus jadwal.");
      }
    });
  };

  // Absensi action
  const openAbsensi = (sch: ScheduleModel, e: React.MouseEvent) => {
    e.stopPropagation();
    setAbsensiScheduleTitle(sch.title);
    const inDojo = athletes.filter((a) => a.dojo === sch.dojo);
    const initialChecklist: { [key: string]: boolean } = {};
    inDojo.forEach((a) => {
      initialChecklist[a.id] = true;
    });
    setAbsensiChecklist(initialChecklist);
    setIsAbsensiModalOpen(true);
  };

  const saveAbsensi = () => {
    const presentCount = Object.values(absensiChecklist).filter(Boolean).length;
    setIsAbsensiModalOpen(false);
    triggerNotification(`Absensi untuk "${absensiScheduleTitle}" berhasil disimpan! Tercatat ${presentCount} atlet hadir.`);
  };

  // Ujian Sabuk updateResult
  const updateExamResult = async (sessionId: string, athleteId: string, result: any) => {
    const session = sessions.find((s) => s.id === sessionId);
    const participant = session?.participants.find((p) => p.athleteId === athleteId);
    const partId = (participant as any)?.id || athleteId;

    try {
      const res = await fetch(apiUrl(`/api/belt-exams/${sessionId}/participants/${partId}`), {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          athlete_id: athleteId,
          athlete_name: participant?.athleteName || "",
          dojo: session?.dojo || "",
          sabuk_awal: participant?.sabukAwal || "",
          sabuk_target: participant?.sabukTarget || "",
          sabuk_awal_color: 0,
          sabuk_target_color: 0,
          result: result === "Belum Ujian" ? "menunggu" : result,
          kenaikan2_tingkat: result === "Kenaikan 2 Tingkat" ? 1 : 0,
          nilai_teknik: "",
          catatan: "",
        }),
      });
      if (res.ok) {
        setSessions((prev) =>
          prev.map((s) => {
            if (s.id !== sessionId) return s;
            return {
              ...s,
              participants: s.participants.map((p) =>
                p.athleteId === athleteId ? { ...p, result } : p
              ),
            };
          })
        );
        triggerNotification(`Hasil ujian atlet berhasil diupdate ke: ${result}!`);
      } else {
        triggerNotification("Gagal menyimpan pembaruan nilai ke database.");
      }
    } catch (err) {
      console.error(err);
      triggerNotification("Kesalahan koneksi saat mengubah hasil ujian.");
    }
  };

  // Verify financial payment
  const verifyPayment = async (id: string) => {
    try {
      const res = await fetch(apiUrl(`/api/payments/bills/${id}/status`), {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: "lunas" }),
      });
      if (res.ok) {
        setPayments((prev) =>
          prev.map((p) =>
            p.id === id
              ? {
                  ...p,
                  status: "Lunas",
                  tanggal: new Date().toLocaleDateString("id-ID"),
                }
              : p
          )
        );
        triggerNotification("Bukti pembayaran iuran berhasil diverifikasi & dikonfirmasi!");
      } else {
        triggerNotification("Gagal memverifikasi iuran di database.");
      }
    } catch (err) {
      console.error(err);
      triggerNotification("Kesalahan koneksi saat memverifikasi pembayaran.");
    }
  };

  // Coach CRUD Handlers
  const openCoachAdd = () => {
    setEditingCoach(null);
    setCoachFormName("");
    if (dojos.length > 0) setCoachFormDojo(dojos[0].name);
    setCoachFormSabuk("Coklat");
    setCoachFormNoHp("");
    setCoachFormStatus("Aktif");
    setIsCoachModalOpen(true);
  };

  const openCoachEdit = (coach: CoachModel) => {
    setEditingCoach(coach);
    setCoachFormName(coach.name);
    setCoachFormDojo(coach.dojo);
    setCoachFormSabuk(coach.sabuk);
    setCoachFormNoHp(coach.noHp);
    setCoachFormStatus(coach.status);
    setIsCoachModalOpen(true);
  };

  const handleSaveCoach = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!coachFormName.trim()) return;

    const data = {
      name: coachFormName,
      dojo: coachFormDojo,
      sabuk: coachFormSabuk,
      noHp: coachFormNoHp,
      status: coachFormStatus,
    };

    if (editingCoach) {
      const success = await updateCoach(editingCoach.id, { ...data, id: editingCoach.id });
      if (success) {
        triggerNotification(`Pelatih ${coachFormName} berhasil diperbarui!`);
      } else {
        triggerNotification("Gagal memperbarui data pelatih.");
      }
    } else {
      const success = await createCoach(data);
      if (success) {
        triggerNotification(`Pelatih baru ${coachFormName} berhasil ditambahkan!`);
      } else {
        triggerNotification("Gagal menambahkan pelatih baru.");
      }
    }
    setIsCoachModalOpen(false);
  };

  const handleDeleteCoach = async (id: string) => {
    const target = coaches.find((c) => c.id === id);
    const name = target ? target.name : "";
    showConfirm("Hapus Pelatih", `Apakah Anda yakin ingin menghapus pelatih ${name}?`, async () => {
      const success = await deleteCoach(id);
      if (success) {
        triggerNotification(`Pelatih ${name} berhasil dihapus.`);
      } else {
        triggerNotification("Gagal menghapus pelatih.");
      }
    });
  };

  // Pengurus CRUD Handlers
  const openPengurusAdd = () => {
    setEditingPengurus(null);
    setPengurusFormName("");
    setPengurusFormRole("Staff");
    setIsPengurusModalOpen(true);
  };

  const openPengurusEdit = (member: PengurusModel) => {
    setEditingPengurus(member);
    setPengurusFormName(member.name);
    setPengurusFormRole(member.role);
    setIsPengurusModalOpen(true);
  };

  const handleSavePengurus = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!pengurusFormName.trim()) return;

    const data = {
      name: pengurusFormName,
      role: pengurusFormRole,
    };

    if (editingPengurus) {
      const success = await updatePengurus(editingPengurus.id, { ...data, id: editingPengurus.id });
      if (success) {
        triggerNotification(`Pengurus ${pengurusFormName} berhasil diperbarui!`);
      } else {
        triggerNotification("Gagal memperbarui data pengurus.");
      }
    } else {
      const success = await createPengurus(data);
      if (success) {
        triggerNotification(`Pengurus baru ${pengurusFormName} berhasil ditambahkan!`);
      } else {
        triggerNotification("Gagal menambahkan pengurus baru.");
      }
    }
    setIsPengurusModalOpen(false);
  };

  const handleDeletePengurus = async (id: string) => {
    const target = pengurus.find((p) => p.id === id);
    const name = target ? target.name : "";
    showConfirm("Hapus Pengurus", `Apakah Anda yakin ingin menghapus pengurus ${name}?`, async () => {
      const success = await deletePengurus(id);
      if (success) {
        triggerNotification(`Pengurus ${name} berhasil dihapus.`);
      } else {
        triggerNotification("Gagal menghapus pengurus.");
      }
    });
  };

  const handleDeleteUser = async (id: string): Promise<boolean> => {
    const target = users.find((u) => u.id === id);
    const name = target ? target.name : "";
    return new Promise<boolean>((resolve) => {
      showConfirm("Hapus Pengguna", `Apakah Anda yakin ingin menghapus akun ${name}?`, async () => {
        const success = await deleteUser(id);
        if (success) {
          triggerNotification(`Akun ${name} berhasil dihapus.`);
          resolve(true);
        } else {
          triggerNotification("Gagal menghapus akun user.");
          resolve(false);
        }
      });
    });
  };

  if (loading) {
    return (
      <div style={{
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        alignItems: "center",
        height: "100vh",
        width: "100vw",
        backgroundColor: "#F8F9FA",
        fontFamily: "'Inter', -apple-system, BlinkMacSystemFont, sans-serif",
        color: "#2D3436",
      }}>
        <div style={{
          textAlign: "center",
          padding: "40px",
          background: "#ffffff",
          borderRadius: "16px",
          boxShadow: "0 10px 25px rgba(0, 0, 0, 0.05)",
          border: "1px solid #E5E7EB",
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          maxWidth: "400px",
          width: "90%",
        }}>
          {/* Animated Spinner with Logo */}
          <div style={{
            position: "relative",
            width: "80px",
            height: "80px",
            marginBottom: "24px",
          }}>
            <div style={{
              boxSizing: "border-box",
              display: "block",
              position: "absolute",
              width: "80px",
              height: "80px",
              border: "6px solid #f3f3f3",
              borderRadius: "50%",
              borderTop: "6px solid #9B1B1B",
              animation: "dp-loading-spin 1.2s cubic-bezier(0.5, 0, 0.5, 1) infinite",
            }} />
            <div style={{
              position: "absolute",
              top: "12px",
              left: "12px",
              width: "56px",
              height: "56px",
              borderRadius: "50%",
              backgroundColor: "#FFFFFF",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              boxShadow: "0 2px 8px rgba(0, 0, 0, 0.05)",
            }}>
              <img 
                src={logoImage} 
                alt="Logo INKAI" 
                style={{ width: "42px", height: "42px", objectFit: "contain" }}
              />
            </div>
          </div>
          
          <h3 style={{ margin: "0 0 8px 0", fontSize: "18px", fontWeight: 600, color: "#2D3436" }}>
            Menghubungkan ke Server
          </h3>
          <p style={{ margin: "0 0 20px 0", fontSize: "14px", color: "#636E72" }}>
            Memuat data Inkai, mohon tunggu sebentar...
          </p>
          
          {/* Progress Bar Shimmer */}
          <div style={{
            width: "100%",
            height: "6px",
            backgroundColor: "#E5E7EB",
            borderRadius: "3px",
            overflow: "hidden",
            position: "relative",
          }}>
            <div style={{
              position: "absolute",
              height: "100%",
              width: "50%",
              backgroundColor: "#9B1B1B",
              borderRadius: "3px",
              animation: "dp-loading-shimmer 1.5s infinite ease-in-out",
            }} />
          </div>
        </div>

        <style>{`
          @keyframes dp-loading-spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
          }
          @keyframes dp-loading-shimmer {
            0% { left: -50%; }
            50% { left: 25%; width: 60%; }
            100% { left: 100%; }
          }
        `}</style>
      </div>
    );
  }

  if (error) {
    return (
      <div style={{
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        alignItems: "center",
        height: "100vh",
        width: "100vw",
        backgroundColor: "#F8F9FA",
        fontFamily: "'Inter', -apple-system, BlinkMacSystemFont, sans-serif",
        color: "#2D3436",
      }}>
        <div style={{
          textAlign: "center",
          padding: "40px",
          background: "#ffffff",
          borderRadius: "16px",
          boxShadow: "0 10px 25px rgba(0, 0, 0, 0.05)",
          border: "1px solid #FCA5A5",
          display: "flex",
          flexDirection: "column",
          alignItems: "center",
          maxWidth: "400px",
          width: "90%",
        }}>
          <div style={{ fontSize: "48px", marginBottom: "16px" }}>⚠️</div>
          <h3 style={{ margin: "0 0 8px 0", fontSize: "18px", fontWeight: 600, color: "#DC2626" }}>
            Koneksi Gagal
          </h3>
          <p style={{ margin: "0 0 24px 0", fontSize: "14px", color: "#636E72", lineHeight: "1.5" }}>
            {error}
          </p>
          <button 
            onClick={() => window.location.reload()} 
            style={{
              padding: "10px 24px",
              backgroundColor: "#9B1B1B",
              color: "#FFFFFF",
              border: "none",
              borderRadius: "8px",
              fontWeight: 600,
              cursor: "pointer",
              boxShadow: "0 4px 12px rgba(155, 27, 27, 0.2)",
              transition: "all 0.2s",
            }}
          >
            Coba Lagi
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="dp-root">
      {/* Sidebar navigation */}
      <DashboardSidebar
        activeMenu={activeMenu}
        setActiveMenu={handleMenuChange}
        isCollapsed={isCollapsed}
        onLogout={onLogout}
        activeRole={activeRole}
        pendingCount={pendingCount}
      />

      <div className="dp-main">
        {/* Top Header bar */}
        <Header
          userName={userName}
          userRole={userRole}
          userPosition={userPosition}
          activeRole={activeRole}
          onActiveRoleChange={setActiveRole}
          onToggleSidebar={() => setIsCollapsed(!isCollapsed)}
          triggerNotification={triggerNotification}
        />

        {/* Content routing Main Router */}
        <MainContent
          activeMenu={activeMenu}
          userRole={activeRole}
          userName={userName}
          userPosition={userPosition}
          currentDate={currentDate}
          athletes={athletes}
          dojos={dojos}
          coaches={coaches}
          schedules={schedules}
          sessions={sessions}
          payments={payments}
          notifications={notifications}
          pengurus={pengurus}
          users={users}
          setActiveMenu={setActiveMenu}
          openAthleteAdd={openAthleteAdd}
          openAthleteEdit={openAthleteEdit}
          deleteAthlete={deleteAthlete}
          openDojoAdd={openDojoAdd}
          openDojoEdit={openDojoEdit}
          deleteDojo={deleteDojo}
          openScheduleEdit={openScheduleEdit}
          deleteSchedule={deleteSchedule}
          openAbsensi={openAbsensi}
          updateExamResult={updateExamResult}
          verifyPayment={verifyPayment}
          triggerNotification={triggerNotification}
          openCoachAdd={openCoachAdd}
          openCoachEdit={openCoachEdit}
          deleteCoach={handleDeleteCoach}
          openPengurusAdd={openPengurusAdd}
          openPengurusEdit={openPengurusEdit}
          deletePengurus={handleDeletePengurus}
          createUser={createUser}
          updateUser={updateUser}
          deleteUser={handleDeleteUser}
        />

        {/* Brand footer */}
        <Footer />
      </div>

      {/* Toast Notification Banner */}
      {notificationMsg && (
        <div className="dp-toast-notification">
          <span>🔔 {notificationMsg}</span>
          <button className="dp-toast-close" onClick={() => setNotificationMsg(null)}>×</button>
        </div>
      )}

      {/* Custom Confirmation Popup Modal */}
      {confirmDialog.isOpen && (
        <div className="dp-modal-overlay" style={{ zIndex: 10000 }}>
          <div className="dp-modal-card sm" style={{ maxWidth: "400px" }}>
            <div className="dp-modal-header" style={{ borderBottom: "none", paddingBottom: "10px" }}>
              <h3 style={{ color: "#D63031", display: "flex", alignItems: "center", gap: "8px", margin: 0 }}>
                <span style={{ fontSize: "20px" }}>⚠️</span> {confirmDialog.title}
              </h3>
              <button 
                className="dp-modal-close-btn" 
                onClick={() => setConfirmDialog((prev) => ({ ...prev, isOpen: false }))}
              >×</button>
            </div>
            <div className="dp-form-body" style={{ padding: "0 20px 20px 20px", textAlign: "center" }}>
              <p style={{ margin: "0", color: "#2D3436", fontSize: "14px", lineHeight: "1.5" }}>
                {confirmDialog.message}
              </p>
            </div>
            <div className="dp-modal-footer" style={{ borderTop: "none", paddingTop: "0", justifyContent: "center", gap: "12px" }}>
              <button 
                type="button" 
                className="dp-secondary-btn" 
                onClick={() => setConfirmDialog((prev) => ({ ...prev, isOpen: false }))}
                style={{ minWidth: "100px" }}
              >
                Batal
              </button>
              <button 
                type="button" 
                className="dp-primary-btn" 
                onClick={confirmDialog.onConfirm}
                style={{ backgroundColor: "#D63031", borderColor: "#D63031", minWidth: "100px" }}
              >
                Hapus
              </button>
            </div>
          </div>
        </div>
      )}

      {/* ===================== MODAL: ATHLETE FORM ===================== */}
      {isAthleteModalOpen && (
        <div className="dp-modal-overlay">
          <div className="dp-modal-card">
            <div className="dp-modal-header">
              <h3>{editingAthlete ? "Edit Data Atlet" : "Tambah Atlet Baru"}</h3>
              <button className="dp-modal-close-btn" onClick={() => setIsAthleteModalOpen(false)}>×</button>
            </div>
            <form onSubmit={saveAthlete}>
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
                <button type="button" className="dp-secondary-btn" onClick={() => setIsAthleteModalOpen(false)}>Batal</button>
                <button type="submit" className="dp-primary-btn">Simpan Data</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* ===================== MODAL: DOJO FORM ===================== */}
      {isDojoModalOpen && (
        <div className="dp-modal-overlay">
          <div className="dp-modal-card">
            <div className="dp-modal-header">
              <h3>{editingDojo ? "Edit Dojo" : "Tambah Dojo Baru"}</h3>
              <button className="dp-modal-close-btn" onClick={() => setIsDojoModalOpen(false)}>×</button>
            </div>
            <form onSubmit={saveDojo}>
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
                <button type="button" className="dp-secondary-btn" onClick={() => setIsDojoModalOpen(false)}>Batal</button>
                <button type="submit" className="dp-primary-btn">Simpan Dojo</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* ===================== MODAL: SCHEDULE FORM ===================== */}
      {isScheduleModalOpen && (
        <div className="dp-modal-overlay">
          <div className="dp-modal-card">
            <div className="dp-modal-header">
              <h3>{editingSchedule ? "Edit Jadwal" : "Tambah Jadwal Baru"}</h3>
              <button className="dp-modal-close-btn" onClick={() => setIsScheduleModalOpen(false)}>×</button>
            </div>
            <form onSubmit={saveSchedule}>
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
                <button type="button" className="dp-secondary-btn" onClick={() => setIsScheduleModalOpen(false)}>Batal</button>
                <button type="submit" className="dp-primary-btn">Simpan Agenda</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* ===================== MODAL: ABSENSI CHECKLIST ===================== */}
      {isAbsensiModalOpen && (
        <div className="dp-modal-overlay">
          <div className="dp-modal-card sm">
            <div className="dp-modal-header">
              <div>
                <h3>Absensi Kehadiran</h3>
                <p style={{ fontSize: "11px", color: "#636E72", margin: "4px 0 0 0" }}>{absensiScheduleTitle}</p>
              </div>
              <button className="dp-modal-close-btn" onClick={() => setIsAbsensiModalOpen(false)}>×</button>
            </div>
            <div className="dp-form-body">
              <div className="dp-absensi-list">
                {athletes
                  .filter((a) => a.dojo === schedules.find((s) => s.title === absensiScheduleTitle)?.dojo)
                  .map((ath) => (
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
                {athletes.filter((a) => a.dojo === schedules.find((s) => s.title === absensiScheduleTitle)?.dojo).length === 0 && (
                  <p style={{ textAlign: "center", padding: "20px 0", color: "#B2BEC3", fontSize: "12px" }}>
                    Tidak ada atlet terdaftar di dojo ini.
                  </p>
                )}
              </div>
            </div>
            <div className="dp-modal-footer">
              <button type="button" className="dp-secondary-btn" onClick={() => setIsAbsensiModalOpen(false)}>Batal</button>
              <button type="button" className="dp-primary-btn" onClick={saveAbsensi}>Simpan Kehadiran</button>
            </div>
          </div>
        </div>
      )}

      {/* ===================== MODAL: COACH FORM ===================== */}
      {isCoachModalOpen && (
        <div className="dp-modal-overlay">
          <div className="dp-modal-card">
            <div className="dp-modal-header">
              <h3>{editingCoach ? "Edit Data Pelatih" : "Tambah Pelatih Baru"}</h3>
              <button className="dp-modal-close-btn" onClick={() => setIsCoachModalOpen(false)}>×</button>
            </div>
            <form onSubmit={handleSaveCoach}>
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
                <button type="button" className="dp-secondary-btn" onClick={() => setIsCoachModalOpen(false)}>Batal</button>
                <button type="submit" className="dp-primary-btn">Simpan Pelatih</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* ===================== MODAL: PENGURUS FORM ===================== */}
      {isPengurusModalOpen && (
        <div className="dp-modal-overlay">
          <div className="dp-modal-card">
            <div className="dp-modal-header">
              <h3>{editingPengurus ? "Edit Anggota Pengurus" : "Tambah Pengurus Baru"}</h3>
              <button className="dp-modal-close-btn" onClick={() => setIsPengurusModalOpen(false)}>×</button>
            </div>
            <form onSubmit={handleSavePengurus}>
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
                <button type="button" className="dp-secondary-btn" onClick={() => setIsPengurusModalOpen(false)}>Batal</button>
                <button type="submit" className="dp-primary-btn">Simpan Pengurus</button>
              </div>
            </form>
          </div>
        </div>
      )}
      {/* ===================== MODAL: AUTO-UPDATE ===================== */}
      {showUpdateModal && updateInfo && (
        <div className="dp-modal-overlay" style={{ zIndex: 9999 }}>
          <div className="dp-modal-card" style={{ maxWidth: "450px", textAlign: "center" }}>
            <div style={{ fontSize: "48px", marginBottom: "16px" }}>🚀</div>
            <h3 style={{ margin: "0 0 8px 0", fontSize: "20px", fontWeight: 800, color: "#2D3436" }}>
              Pembaruan Tersedia!
            </h3>
            <p style={{ margin: "0 0 20px 0", fontSize: "14px", color: "#636E72" }}>
              Versi terbaru <strong>{updateInfo.latest_version}</strong> telah dirilis.
            </p>
            
            <div style={{ backgroundColor: "#F3F4F6", padding: "16px", borderRadius: "12px", textAlign: "left", marginBottom: "24px" }}>
              <h4 style={{ margin: "0 0 8px 0", fontSize: "13px", color: "#4B5563" }}>Catatan Rilis:</h4>
              <ul style={{ margin: 0, paddingLeft: "20px", fontSize: "13px", color: "#4B5563" }}>
                {updateInfo.changelog && updateInfo.changelog.map((log: string, idx: number) => (
                  <li key={idx} style={{ marginBottom: "4px" }}>{log}</li>
                ))}
              </ul>
            </div>

            <div style={{ display: "flex", gap: "12px" }}>
              <button 
                type="button" 
                className="dp-secondary-btn" 
                onClick={() => setShowUpdateModal(false)}
                style={{ flex: 1 }}
              >
                Nanti Saja
              </button>
              <button 
                type="button" 
                className="dp-primary-btn" 
                onClick={() => {
                  // Direct to EXE download for desktop, APK for android
                  // Since this is the desktop frontend, we default to downloading the EXE
                  window.location.href = updateInfo.exe_url;
                  setShowUpdateModal(false);
                }}
                style={{ flex: 2, background: "#10B981", boxShadow: "0 4px 12px rgba(16, 185, 129, 0.3)" }}
              >
                Unduh Pembaruan
              </button>
            </div>
          </div>
        </div>
      )}

    </div>
  );
}
