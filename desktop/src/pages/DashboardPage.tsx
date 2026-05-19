import { useState, useEffect } from "react";
import "./DashboardPage.css";
import logoImage from "../assets/Logo.png";

interface DashboardPageProps {
  onLogout: () => void;
  userRole?: string;
  userName?: string;
  userPosition?: string;
}

interface MenuEntry {
  id: string;
  category: string;
  label: string;
}

// Interfaces
interface AthleteProfileDetail {
  tempatTanggalLahir: string;
  jenisKelamin: string;
  golonganDarah: string;
  alamat: string;
  email: string;
  noHp: string;
  sekolah: string;
  ayah: string;
  ibu: string;
  emailOrtu: string;
  kontakDaruratNama: string;
  kontakDaruratHubungan: string;
  kontakDaruratHp: string;
  alergi: string;
  riwayatCedera: string;
}

interface AthleteModel {
  id: string;
  name: string;
  dojo: string;
  sabuk: string;
  sabukLabel: string;
  sabukColor: string;
  pelatih: string;
  tglMasuk: string;
  status: string;
  avatarUrl: string;
  profile: AthleteProfileDetail;
}

interface DojoSummaryDetail {
  namaSingkat: string;
  alamat: string;
  telepon: string;
  email: string;
  tahunBerdiri: string;
  ketua: string;
  sekretaris: string;
  bendahara: string;
  totalAtlet: number;
  totalPelatih: number;
  totalPengurus: number;
  jadwalAktif: number;
}

interface DojoModel {
  id: string;
  name: string;
  kota: string;
  provinsi: string;
  pengurus: string;
  jumlahPelatih: number;
  jumlahAtlet: number;
  status: string;
  imageUrl: string;
  lokasiLabel: string;
  summary: DojoSummaryDetail;
}

interface CoachModel {
  id: string;
  name: string;
  sabuk: string;
  dojo: string;
  noHp: string;
  status: string;
}

interface ScheduleModel {
  id: string;
  title: string;
  dojo: string;
  date: string; // YYYY-MM-DD
  hari: string;
  jam: string;
  pelatih: string;
  type: "Latihan" | "Ujian" | "Kejuaraan";
  desc?: string;
}

interface BeltExamParticipant {
  athleteId: string;
  athleteName: string;
  sabukAwal: string;
  sabukTarget: string;
  result: "Lulus" | "Kenaikan 2 Tingkat" | "Mengulang" | "Belum Ujian";
}

interface BeltExamSession {
  id: string;
  title: string;
  dojo: string;
  tanggal: string; // YYYY-MM-DD
  waktu: string;
  pelatih: string;
  status: "Selesai" | "Terjadwal" | "Berlangsung";
  participants: BeltExamParticipant[];
}

interface PaymentModel {
  id: string;
  atletName: string;
  dojo: string;
  bulan: string;
  jumlah: string;
  status: string;
  tanggal: string;
}

// Side Nav Icons Helpers
function SidebarIcon({ name }: { name: string }) {
  switch (name) {
    case "dashboard":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <rect x="3" y="3" width="7" height="9" rx="1" />
          <rect x="14" y="3" width="7" height="5" rx="1" />
          <rect x="14" y="12" width="7" height="9" rx="1" />
          <rect x="3" y="16" width="7" height="5" rx="1" />
        </svg>
      );
    case "atlet":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
          <circle cx="9" cy="7" r="4" />
          <path d="M23 21v-2a4 4 0 0 0-3-3.87" />
          <path d="M16 3.13a4 4 0 0 1 0 7.75" />
        </svg>
      );
    case "dojo":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
          <polyline points="9 22 9 12 15 12 15 22" />
        </svg>
      );
    case "pelatih":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
          <circle cx="8.5" cy="7" r="4" />
          <polyline points="17 11 19 13 23 9" />
        </svg>
      );
    case "pengurus":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
          <path d="M12 8v4" />
          <path d="M12 16h.01" />
        </svg>
      );
    case "jadwalAbsensi":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <rect x="3" y="4" width="18" height="18" rx="2" ry="2" />
          <line x1="16" y1="2" x2="16" y2="6" />
          <line x1="8" y1="2" x2="8" y2="6" />
          <line x1="3" y1="10" x2="21" y2="10" />
        </svg>
      );
    case "ujianSabuk":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <circle cx="12" cy="8" r="7" />
          <polyline points="8.21 13.89 7 23 12 20 17 23 15.79 13.88" />
        </svg>
      );
    case "iuranPembayaran":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <rect x="1" y="4" width="22" height="16" rx="2" ry="2" />
          <line x1="1" y1="10" x2="23" y2="10" />
        </svg>
      );
    case "laporan":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
          <polyline points="14 2 14 8 20 8" />
          <line x1="16" y1="13" x2="8" y2="13" />
          <line x1="16" y1="17" x2="8" y2="17" />
        </svg>
      );
    case "pengaturan":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <circle cx="12" cy="12" r="3" />
          <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z" />
        </svg>
      );
    case "manajemenUser":
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <circle cx="12" cy="7" r="4" />
          <path d="M5.5 21v-2a4 4 0 0 1 4-4h5a4 4 0 0 1 4 4v2" />
        </svg>
      );
    default:
      return (
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
          <circle cx="12" cy="12" r="10" />
        </svg>
      );
  }
}

export default function DashboardPage({
  onLogout,
  userRole = "Pengurus",
  userName = "Sensei Kim Hariyono",
  userPosition = "Ketua Bidang Pembinaan Prestasi"
}: DashboardPageProps) {
  const [activeMenu, setActiveMenu] = useState("dashboard");
  const [currentDate, setCurrentDate] = useState("");
  const [isSidebarCollapsed, setIsSidebarCollapsed] = useState(false);
  const [notificationMsg, setNotificationMsg] = useState<string | null>(null);

  // Lists & States of features (Loaded completely with Mock Data)
  const [athletes, setAthletes] = useState<AthleteModel[]>([
    {
      id: "1",
      name: "Muhammad Rafly",
      dojo: "Dojo GOR Sasana",
      sabuk: "Coklat",
      sabukLabel: "Kyu 3",
      sabukColor: "#8B4513",
      pelatih: "Senpai Bambang Wijaya",
      tglMasuk: "2023-01-15",
      status: "Aktif",
      avatarUrl: "MR",
      profile: {
        tempatTanggalLahir: "Pasuruan, 12 April 2008",
        jenisKelamin: "Laki-laki",
        golonganDarah: "O",
        alamat: "Jl. Diponegoro No. 24, Pasuruan",
        email: "rafly@gmail.com",
        noHp: "081234567890",
        sekolah: "SMA Negeri 1 Pasuruan",
        ayah: "Supardi",
        ibu: "Sulastri",
        emailOrtu: "supardi@gmail.com",
        kontakDaruratNama: "Supardi",
        kontakDaruratHubungan: "Ayah",
        kontakDaruratHp: "081234567891",
        alergi: "Tidak ada",
        riwayatCedera: "Pernah terkilir pergelangan tangan kiri (2024)",
      },
    },
    {
      id: "2",
      name: "Siti Lestari",
      dojo: "Dojo Bangil",
      sabuk: "Kuning",
      sabukLabel: "Kyu 7",
      sabukColor: "#FFD700",
      pelatih: "Senpai Rudi Hartono",
      tglMasuk: "2023-05-10",
      status: "Aktif",
      avatarUrl: "SL",
      profile: {
        tempatTanggalLahir: "Bangil, 08 September 2010",
        jenisKelamin: "Perempuan",
        golonganDarah: "A",
        alamat: "Jl. Gajah Mada No. 15, Bangil",
        email: "siti.lestari@gmail.com",
        noHp: "085678901234",
        sekolah: "SMP Negeri 1 Bangil",
        ayah: "Jatmiko",
        ibu: "Wahyuni",
        emailOrtu: "jatmiko@gmail.com",
        kontakDaruratNama: "Wahyuni",
        kontakDaruratHubungan: "Ibu",
        kontakDaruratHp: "085678901235",
        alergi: "Alergi Seafood",
        riwayatCedera: "Tidak ada",
      },
    },
    {
      id: "3",
      name: "Budi Santoso",
      dojo: "Dojo Pandaan",
      sabuk: "Hitam",
      sabukLabel: "Dan 1",
      sabukColor: "#000000",
      pelatih: "Sensei Heru Prasetyo",
      tglMasuk: "2021-08-20",
      status: "Aktif",
      avatarUrl: "BS",
      profile: {
        tempatTanggalLahir: "Pandaan, 22 Juni 2005",
        jenisKelamin: "Laki-laki",
        golonganDarah: "B",
        alamat: "Jl. Kasri No. 4, Pandaan",
        email: "budi.s@gmail.com",
        noHp: "087788990011",
        sekolah: "SMA Negeri 1 Pandaan",
        ayah: "Sumardi",
        ibu: "Hartini",
        emailOrtu: "sumardi@gmail.com",
        kontakDaruratNama: "Sumardi",
        kontakDaruratHubungan: "Ayah",
        kontakDaruratHp: "087788990012",
        alergi: "Tidak ada",
        riwayatCedera: "Retak tulang selangka kanan (2022 - Sembuh total)",
      },
    },
    {
      id: "4",
      name: "Aditya Wijaya",
      dojo: "Dojo GOR Sasana",
      sabuk: "Hijau",
      sabukLabel: "Kyu 5",
      sabukColor: "#228B22",
      pelatih: "Senpai Bambang Wijaya",
      tglMasuk: "2023-11-01",
      status: "Aktif",
      avatarUrl: "AW",
      profile: {
        tempatTanggalLahir: "Pasuruan, 14 Februari 2009",
        jenisKelamin: "Laki-laki",
        golonganDarah: "AB",
        alamat: "Jl. Pattimura No. 9, Pasuruan",
        email: "aditya.w@gmail.com",
        noHp: "082123456789",
        sekolah: "SMP Negeri 2 Pasuruan",
        ayah: "Heri Wijaya",
        ibu: "Endang",
        emailOrtu: "heri@gmail.com",
        kontakDaruratNama: "Heri Wijaya",
        kontakDaruratHubungan: "Ayah",
        kontakDaruratHp: "082123456780",
        alergi: "Debu",
        riwayatCedera: "Tidak ada",
      },
    },
  ]);

  const [dojos, setDojos] = useState<DojoModel[]>([
    {
      id: "1",
      name: "Dojo GOR Sasana",
      kota: "Pasuruan",
      provinsi: "Jawa Timur",
      pengurus: "Bambang Wijaya",
      jumlahPelatih: 3,
      jumlahAtlet: 45,
      status: "Aktif",
      imageUrl: "gor",
      lokasiLabel: "Pasuruan Kota",
      summary: {
        namaSingkat: "GOR Sasana",
        alamat: "Jl. Stadion No. 12, GOR Sasana Pasuruan",
        telepon: "08123456789",
        email: "gorsasana@inkai-pas.or.id",
        tahunBerdiri: "2018",
        ketua: "Bambang Wijaya",
        sekretaris: "Rudi Hartono",
        bendahara: "Lilis Indah",
        totalAtlet: 45,
        totalPelatih: 3,
        totalPengurus: 4,
        jadwalAktif: 4,
      },
    },
    {
      id: "2",
      name: "Dojo Bangil",
      kota: "Bangil",
      provinsi: "Jawa Timur",
      pengurus: "Ahmad Sodik",
      jumlahPelatih: 2,
      jumlahAtlet: 28,
      status: "Aktif",
      imageUrl: "bangil",
      lokasiLabel: "Kec. Bangil",
      summary: {
        namaSingkat: "Dojo Bangil",
        alamat: "Jl. Merdeka No. 45, Kompleks GOR Bangil",
        telepon: "08198765432",
        email: "dojobangil@inkai-pas.or.id",
        tahunBerdiri: "2020",
        ketua: "Ahmad Sodik",
        sekretaris: "Siti Rahma",
        bendahara: "Eko Prasetyo",
        totalAtlet: 28,
        totalPelatih: 2,
        totalPengurus: 3,
        jadwalAktif: 3,
      },
    },
    {
      id: "3",
      name: "Dojo Pandaan",
      kota: "Pandaan",
      provinsi: "Jawa Timur",
      pengurus: "Heru Prasetyo",
      jumlahPelatih: 4,
      jumlahAtlet: 51,
      status: "Aktif",
      imageUrl: "pandaan",
      lokasiLabel: "Kec. Pandaan",
      summary: {
        namaSingkat: "Dojo Pandaan",
        alamat: "Jl. Kasri No. 8, Pandaan, Pasuruan",
        telepon: "08211223344",
        email: "dojopandaan@inkai-pas.or.id",
        tahunBerdiri: "2015",
        ketua: "Heru Prasetyo",
        sekretaris: "Dewi Lestari",
        bendahara: "Farhan Malik",
        totalAtlet: 51,
        totalPelatih: 4,
        totalPengurus: 5,
        jadwalAktif: 5,
      },
    },
  ]);

  const [coaches] = useState<CoachModel[]>([
    {
      id: "1",
      name: "Sensei Heru Prasetyo",
      sabuk: "Hitam (Dan 4)",
      dojo: "Dojo Pandaan",
      noHp: "081234567890",
      status: "Aktif",
    },
    {
      id: "2",
      name: "Senpai Bambang Wijaya",
      sabuk: "Hitam (Dan 2)",
      dojo: "Dojo GOR Sasana",
      noHp: "081987654321",
      status: "Aktif",
    },
    {
      id: "3",
      name: "Senpai Rudi Hartono",
      sabuk: "Hitam (Dan 1)",
      dojo: "Dojo Bangil",
      noHp: "085678901234",
      status: "Aktif",
    },
  ]);

  // High-Fidelity Schedules matching Flutter Calendar Event representation
  const [schedules, setSchedules] = useState<ScheduleModel[]>([
    {
      id: "1",
      title: "Latihan Rutin Kumite",
      dojo: "Dojo GOR Sasana",
      date: "2026-05-20",
      hari: "Rabu",
      jam: "15:30 - 17:30",
      pelatih: "Senpai Bambang Wijaya",
      type: "Latihan",
      desc: "Fokus latihan pada kombinasi serangan gyaku tsuki dan pertahanan luwes.",
    },
    {
      id: "2",
      title: "Latihan Rutin Kata & Kihon",
      dojo: "Dojo Pandaan",
      date: "2026-05-23",
      hari: "Sabtu",
      jam: "08:00 - 10:00",
      pelatih: "Sensei Heru Prasetyo",
      type: "Latihan",
      desc: "Latihan pengulangan Kata wajib Heian 1 sampai Heian 5.",
    },
    {
      id: "3",
      title: "Latihan Khusus Atlet Sabuk Coklat/Hitam",
      dojo: "Dojo GOR Sasana",
      date: "2026-05-24",
      hari: "Minggu",
      jam: "15:00 - 18:00",
      pelatih: "Sensei Heru Prasetyo",
      type: "Latihan",
      desc: "Persiapan fisik taktis menjelang Kejuaraan Kabupaten.",
    },
    {
      id: "4",
      title: "Ujian Kenaikan Sabuk Semester Ganjil 2026",
      dojo: "Dojo GOR Sasana",
      date: "2026-06-02",
      hari: "Selasa",
      jam: "08:00 - 12:00",
      pelatih: "Sensei Heru Prasetyo",
      type: "Ujian",
      desc: "Ujian periodik kenaikan sabuk dari Kyu 8 hingga Kyu 1.",
    },
    {
      id: "5",
      title: "Piala Inkai Pasuruan Open Ke-X",
      dojo: "Dojo Pandaan",
      date: "2026-06-15",
      hari: "Senin",
      jam: "08:00 - 17:00",
      pelatih: "Sensei Heru Prasetyo",
      type: "Kejuaraan",
      desc: "Kejuaraan daerah karate antar dojo Inkai se-Kabupaten.",
    },
  ]);

  // High-Fidelity Belt Exam Sessions Roster
  const [sessions, setSessions] = useState<BeltExamSession[]>([
    {
      id: "S01",
      title: "Ujian Kenaikan Sabuk Semester Genap 2025",
      dojo: "Dojo Pandaan",
      tanggal: "2025-12-14",
      waktu: "08:00 - 13:00 WIB",
      pelatih: "Sensei Heru Prasetyo",
      status: "Selesai",
      participants: [
        { athleteId: "1", athleteName: "Muhammad Rafly", sabukAwal: "Hijau", sabukTarget: "Biru", result: "Lulus" },
        { athleteId: "2", athleteName: "Siti Lestari", sabukAwal: "Putih", sabukTarget: "Kuning", result: "Lulus" },
        { athleteId: "3", athleteName: "Budi Santoso", sabukAwal: "Coklat", sabukTarget: "Hitam", result: "Lulus" },
        { athleteId: "4", athleteName: "Aditya Wijaya", sabukAwal: "Putih", sabukTarget: "Hijau", result: "Kenaikan 2 Tingkat" },
      ],
    },
    {
      id: "S02",
      title: "Ujian Kenaikan Sabuk Semester Ganjil 2026",
      dojo: "Dojo GOR Sasana",
      tanggal: "2026-06-02",
      waktu: "08:00 - 12:00 WIB",
      pelatih: "Sensei Heru Prasetyo",
      status: "Terjadwal",
      participants: [
        { athleteId: "1", athleteName: "Muhammad Rafly", sabukAwal: "Coklat", sabukTarget: "Hitam", result: "Belum Ujian" },
        { athleteId: "2", athleteName: "Siti Lestari", sabukAwal: "Kuning", sabukTarget: "Hijau", result: "Belum Ujian" },
        { athleteId: "4", athleteName: "Aditya Wijaya", sabukAwal: "Hijau", sabukTarget: "Biru", result: "Belum Ujian" },
      ],
    },
  ]);

  const [payments, setPayments] = useState<PaymentModel[]>([
    {
      id: "1",
      atletName: "Muhammad Rafly",
      dojo: "Dojo GOR Sasana",
      bulan: "Mei 2026",
      jumlah: "Rp 150.000",
      status: "Lunas",
      tanggal: "2026-05-02",
    },
    {
      id: "2",
      atletName: "Siti Lestari",
      dojo: "Dojo Bangil",
      bulan: "Mei 2026",
      jumlah: "Rp 150.000",
      status: "Pending",
      tanggal: "2026-05-18",
    },
    {
      id: "3",
      atletName: "Aditya Wijaya",
      dojo: "Dojo GOR Sasana",
      bulan: "Mei 2026",
      jumlah: "Rp 150.000",
      status: "Belum Bayar",
      tanggal: "-",
    },
  ]);

  // Selected item references
  const [selectedAthleteId, setSelectedAthleteId] = useState<string | null>(null);
  const [selectedDojoId, setSelectedDojoId] = useState<string | null>(null);
  const [athleteTab, setAthleteTab] = useState<"bio" | "ortu" | "medis">("bio");

  // High-Fidelity Calendar State for "Jadwal & Absensi" (ScheduleScreen)
  const today = new Date();
  const [calendarMonth, setCalendarMonth] = useState(today.getMonth());
  const [calendarYear, setCalendarYear] = useState(today.getFullYear());
  const [selectedCalendarDate, setSelectedCalendarDate] = useState<string>(
    `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, "0")}-${String(today.getDate()).padStart(2, "0")}`
  );
  const [scheduleFilterType, setScheduleFilterType] = useState<string>("Semua");

  // High-Fidelity Belt Exam Tabs State
  const [beltExamTab, setBeltExamTab] = useState<"sesi" | "peserta" | "kenaikan2">("sesi");
  const [selectedSessionId, setSelectedSessionId] = useState<string>("S02");
  const [examSearchQuery, setExamSearchQuery] = useState("");

  // General Filter States
  const [searchQuery, setSearchQuery] = useState("");
  const [filterDojo, setFilterDojo] = useState("");

  // Modal visibility states
  const [isAthleteModalOpen, setIsAthleteModalOpen] = useState(false);
  const [editingAthlete, setEditingAthlete] = useState<AthleteModel | null>(null);

  const [isDojoModalOpen, setIsDojoModalOpen] = useState(false);
  const [editingDojo, setEditingDojo] = useState<DojoModel | null>(null);

  const [isScheduleModalOpen, setIsScheduleModalOpen] = useState(false);
  const [editingSchedule, setEditingSchedule] = useState<ScheduleModel | null>(null);

  // Form Fields State
  const [athleteFormName, setAthleteFormName] = useState("");
  const [athleteFormDojo, setAthleteFormDojo] = useState("Dojo GOR Sasana");
  const [athleteFormSabuk, setAthleteFormSabuk] = useState("Putih");
  const [athleteFormPelatih, setAthleteFormPelatih] = useState("Senpai Bambang Wijaya");
  const [athleteFormStatus, setAthleteFormStatus] = useState("Aktif");
  const [athleteFormEmail, setAthleteFormEmail] = useState("");
  const [athleteFormNoHp, setAthleteFormNoHp] = useState("");
  const [athleteFormAlamat, setAthleteFormAlamat] = useState("");

  const [dojoFormName, setDojoFormName] = useState("");
  const [dojoFormKota, setDojoFormKota] = useState("Pasuruan");
  const [dojoFormProvinsi, setDojoFormProvinsi] = useState("Jawa Timur");
  const [dojoFormKetua, setDojoFormKetua] = useState("");
  const [dojoFormTelepon, setDojoFormTelepon] = useState("");
  const [dojoFormEmail, setDojoFormEmail] = useState("");

  const [scheduleFormTitle, setScheduleFormTitle] = useState("");
  const [scheduleFormDojo, setScheduleFormDojo] = useState("Dojo GOR Sasana");
  const [scheduleFormDate, setScheduleFormDate] = useState("2026-05-24");
  const [scheduleFormJam, setScheduleFormJam] = useState("15:30 - 17:30");
  const [scheduleFormPelatih, setScheduleFormPelatih] = useState("Senpai Bambang Wijaya");
  const [scheduleFormType, setScheduleFormType] = useState<"Latihan" | "Ujian" | "Kejuaraan">("Latihan");
  const [scheduleFormDesc, setScheduleFormDesc] = useState("");

  const [isAbsensiModalOpen, setIsAbsensiModalOpen] = useState(false);
  const [absensiScheduleTitle, setAbsensiScheduleTitle] = useState("");
  const [absensiChecklist, setAbsensiChecklist] = useState<{ [key: string]: boolean }>({});

  const [isDownloading, setIsDownloading] = useState<string | null>(null);

  // Date formatted display in Topbar
  useEffect(() => {
    const days = ["Minggu", "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"];
    const months = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember",
    ];
    const now = new Date();
    setCurrentDate(`${days[now.getDay()]}, ${now.getDate()} ${months[now.getMonth()]} ${now.getFullYear()}`);
  }, []);

  // Show auto-dismiss notification toast
  const triggerNotification = (msg: string) => {
    setNotificationMsg(msg);
    setTimeout(() => {
      setNotificationMsg(null);
    }, 4000);
  };

  // Helper Sabuk color lookup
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
    setAthleteFormDojo("Dojo GOR Sasana");
    setAthleteFormSabuk("Putih");
    setAthleteFormPelatih("Senpai Bambang Wijaya");
    setAthleteFormStatus("Aktif");
    setAthleteFormEmail("");
    setAthleteFormNoHp("");
    setAthleteFormAlamat("");
    setIsAthleteModalOpen(true);
  };

  const openAthleteEdit = (ath: AthleteModel, e: React.MouseEvent) => {
    e.stopPropagation();
    setEditingAthlete(ath);
    setAthleteFormName(ath.name);
    setAthleteFormDojo(ath.dojo);
    setAthleteFormSabuk(ath.sabuk);
    setAthleteFormPelatih(ath.pelatih);
    setAthleteFormStatus(ath.status);
    setAthleteFormEmail(ath.profile.email);
    setAthleteFormNoHp(ath.profile.noHp);
    setAthleteFormAlamat(ath.profile.alamat);
    setIsAthleteModalOpen(true);
  };

  const saveAthlete = (e: React.FormEvent) => {
    e.preventDefault();
    if (!athleteFormName.trim()) return;

    if (editingAthlete) {
      setAthletes(
        athletes.map((a) =>
          a.id === editingAthlete.id
            ? {
                ...a,
                name: athleteFormName,
                dojo: athleteFormDojo,
                sabuk: athleteFormSabuk,
                sabukLabel: getSabukLabel(athleteFormSabuk),
                sabukColor: getSabukColor(athleteFormSabuk),
                pelatih: athleteFormPelatih,
                status: athleteFormStatus,
                profile: {
                  ...a.profile,
                  email: athleteFormEmail,
                  noHp: athleteFormNoHp,
                  alamat: athleteFormAlamat,
                },
              }
            : a
        )
      );
      triggerNotification(`Data Atlet ${athleteFormName} berhasil diperbarui!`);
    } else {
      const newId = String(athletes.length + 1);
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

      setAthletes([...athletes, newAthlete]);
      setSelectedAthleteId(newId);
      triggerNotification(`Atlet Baru ${athleteFormName} berhasil ditambahkan!`);
    }
    setIsAthleteModalOpen(false);
  };

  const deleteAthlete = (id: string, e: React.MouseEvent) => {
    e.stopPropagation();
    const target = athletes.find((a) => a.id === id);
    if (!target) return;
    if (confirm(`Apakah Anda yakin ingin menghapus atlet ${target.name}?`)) {
      setAthletes(athletes.filter((a) => a.id !== id));
      if (selectedAthleteId === id) setSelectedAthleteId(null);
      triggerNotification(`Data Atlet ${target.name} berhasil dihapus.`);
    }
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

  const openDojoEdit = (doj: DojoModel, e: React.MouseEvent) => {
    e.stopPropagation();
    setEditingDojo(doj);
    setDojoFormName(doj.name);
    setDojoFormKota(doj.kota);
    setDojoFormProvinsi(doj.provinsi);
    setDojoFormKetua(doj.summary.ketua);
    setDojoFormTelepon(doj.summary.telepon);
    setDojoFormEmail(doj.summary.email);
    setIsDojoModalOpen(true);
  };

  const saveDojo = (e: React.FormEvent) => {
    e.preventDefault();
    if (!dojoFormName.trim()) return;

    if (editingDojo) {
      setDojos(
        dojos.map((d) =>
          d.id === editingDojo.id
            ? {
                ...d,
                name: dojoFormName,
                kota: dojoFormKota,
                provinsi: dojoFormProvinsi,
                pengurus: dojoFormKetua,
                summary: {
                  ...d.summary,
                  ketua: dojoFormKetua,
                  telepon: dojoFormTelepon,
                  email: dojoFormEmail,
                },
              }
            : d
        )
      );
      triggerNotification(`Dojo ${dojoFormName} berhasil diperbarui!`);
    } else {
      const newId = String(dojos.length + 1);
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
      setDojos([...dojos, newDojo]);
      setSelectedDojoId(newId);
      triggerNotification(`Dojo Baru ${dojoFormName} berhasil ditambahkan!`);
    }
    setIsDojoModalOpen(false);
  };

  const deleteDojo = (id: string, e: React.MouseEvent) => {
    e.stopPropagation();
    const target = dojos.find((d) => d.id === id);
    if (!target) return;
    if (confirm(`Apakah Anda yakin ingin menghapus ${target.name}?`)) {
      setDojos(dojos.filter((d) => d.id !== id));
      if (selectedDojoId === id) setSelectedDojoId(null);
      triggerNotification(`Dojo ${target.name} berhasil dihapus.`);
    }
  };

  // Schedule & Calendar CRUD
  const openScheduleAdd = () => {
    setEditingSchedule(null);
    setScheduleFormTitle("");
    setScheduleFormDojo("Dojo GOR Sasana");
    setScheduleFormDate(selectedCalendarDate);
    setScheduleFormJam("15:30 - 17:30");
    setScheduleFormPelatih("Senpai Bambang Wijaya");
    setScheduleFormType("Latihan");
    setScheduleFormDesc("");
    setIsScheduleModalOpen(true);
  };

  const openScheduleEdit = (sch: ScheduleModel, e: React.MouseEvent) => {
    e.stopPropagation();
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

  const saveSchedule = (e: React.FormEvent) => {
    e.preventDefault();
    if (!scheduleFormTitle.trim()) return;

    // Helper calculate day name from date
    const dayNames = ["Minggu", "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu"];
    const eventDate = new Date(scheduleFormDate);
    const dayName = dayNames[eventDate.getDay()];

    if (editingSchedule) {
      setSchedules(
        schedules.map((s) =>
          s.id === editingSchedule.id
            ? {
                ...s,
                title: scheduleFormTitle,
                dojo: scheduleFormDojo,
                date: scheduleFormDate,
                hari: dayName,
                jam: scheduleFormJam,
                pelatih: scheduleFormPelatih,
                type: scheduleFormType,
                desc: scheduleFormDesc,
              }
            : s
        )
      );
      triggerNotification(`Jadwal "${scheduleFormTitle}" berhasil diperbarui!`);
    } else {
      const newId = String(schedules.length + 1);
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
      setSchedules([...schedules, newSch]);
      triggerNotification(`Jadwal Baru "${scheduleFormTitle}" berhasil dibuat!`);
    }
    setIsScheduleModalOpen(false);
  };

  const deleteSchedule = (id: string, e: React.MouseEvent) => {
    e.stopPropagation();
    const target = schedules.find((s) => s.id === id);
    if (!target) return;
    if (confirm(`Apakah Anda yakin ingin menghapus jadwal "${target.title}"?`)) {
      setSchedules(schedules.filter((s) => s.id !== id));
      triggerNotification(`Jadwal "${target.title}" berhasil dihapus.`);
    }
  };

  // Calendar Helper Builders
  const monthNames = [
    "Januari", "Februari", "Maret", "April", "Mei", "Juni",
    "Juli", "Agustus", "September", "Oktober", "November", "Desember"
  ];

  const handlePrevMonth = () => {
    if (calendarMonth === 0) {
      setCalendarMonth(11);
      setCalendarYear(calendarYear - 1);
    } else {
      setCalendarMonth(calendarMonth - 1);
    }
  };

  const handleNextMonth = () => {
    if (calendarMonth === 11) {
      setCalendarMonth(0);
      setCalendarYear(calendarYear + 1);
    } else {
      setCalendarMonth(calendarMonth + 1);
    }
  };

  // Generate complete calendar grid array for currently displayed Month
  const buildCalendarDays = () => {
    const startDayIndex = new Date(calendarYear, calendarMonth, 1).getDay(); // Starting weekday (Sunday = 0, Mon = 1)
    const totalDays = new Date(calendarYear, calendarMonth + 1, 0).getDate(); // Days in current month

    const daysGrid: (number | null)[] = [];
    // Fill leading empty padding cells
    for (let i = 0; i < startDayIndex; i++) {
      daysGrid.push(null);
    }
    // Fill days of the month
    for (let i = 1; i <= totalDays; i++) {
      daysGrid.push(i);
    }
    return daysGrid;
  };

  // Next Upcoming Event calculation
  const getNextUpcomingEvent = () => {
    const nowTime = new Date().getTime();
    const futureEvents = schedules
      .filter((s) => new Date(s.date).getTime() >= nowTime)
      .sort((a, b) => new Date(a.date).getTime() - new Date(b.date).getTime());
    return futureEvents[0] || null;
  };

  const nextUpcoming = getNextUpcomingEvent();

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

  // Ujian Sabuk results confirmation verification
  const verifyExamResult = (sessionId: string, athleteId: string, newResult: "Lulus" | "Kenaikan 2 Tingkat" | "Mengulang") => {
    setSessions(
      sessions.map((s) => {
        if (s.id !== sessionId) return s;
        return {
          ...s,
          participants: s.participants.map((p) =>
            p.athleteId === athleteId ? { ...p, result: newResult } : p
          ),
        };
      })
    );
    triggerNotification(`Hasil ujian atlet berhasil diupdate ke: ${newResult}!`);
  };

  // Financial payment conformation
  const verifyPayment = (id: string) => {
    setPayments(
      payments.map((p) =>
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
  };

  // Simulated Report downloading
  const downloadReport = (name: string) => {
    setIsDownloading(name);
    setTimeout(() => {
      setIsDownloading(null);
      triggerNotification(`Laporan ${name} berhasil diunduh ke folder Downloads!`);
    }, 2500);
  };

  const menuCategories = ["MENU UTAMA", "AKTIVITAS", "KEUANGAN", "LAPORAN", "PENGATURAN"];

  const selectedAthlete = athletes.find((a) => a.id === selectedAthleteId);
  const selectedDojo = dojos.find((d) => d.id === selectedDojoId);
  const activeSession = sessions.find((s) => s.id === selectedSessionId);

  // Consolidated participant registry for Tab 2 search/table
  const allExamParticipants = sessions.flatMap((s) =>
    s.participants.map((p) => ({
      ...p,
      sessionId: s.id,
      sessionTitle: s.title,
      dojo: s.dojo,
      tanggal: s.tanggal,
    }))
  );

  const filteredExamParticipants = allExamParticipants.filter((p) => {
    const matchQuery =
      p.athleteName.toLowerCase().includes(examSearchQuery.toLowerCase()) ||
      p.dojo.toLowerCase().includes(examSearchQuery.toLowerCase()) ||
      p.sessionTitle.toLowerCase().includes(examSearchQuery.toLowerCase());
    return matchQuery;
  });

  const doublePromotionParticipants = allExamParticipants.filter(
    (p) => p.result === "Kenaikan 2 Tingkat"
  );

  // Filtering general states
  const filteredAthletes = athletes.filter((a) => {
    const matchSearch =
      a.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      a.dojo.toLowerCase().includes(searchQuery.toLowerCase());
    const matchDojo = filterDojo ? a.dojo === filterDojo : true;
    return matchSearch && matchDojo;
  });

  const filteredDojos = dojos.filter((d) => {
    return d.name.toLowerCase().includes(searchQuery.toLowerCase()) || d.kota.toLowerCase().includes(searchQuery.toLowerCase());
  });

  // Calendar filtration events for current displayed date + type chip
  const getEventsForDay = (dayNum: number) => {
    const dayString = `${calendarYear}-${String(calendarMonth + 1).padStart(2, "0")}-${String(dayNum).padStart(2, "0")}`;
    return schedules.filter((s) => {
      const matchDate = s.date === dayString;
      const matchType = scheduleFilterType === "Semua" ? true : s.type === scheduleFilterType;
      return matchDate && matchType;
    });
  };

  return (
    <div className="dp-root">
      {/* Toast Notification Banner */}
      {notificationMsg && (
        <div className="dp-notification-toast">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <polyline points="20 6 9 17 4 12" />
          </svg>
          <span>{notificationMsg}</span>
        </div>
      )}

      {/* Sidebar Panel */}
      <aside className={`dp-sidebar ${isSidebarCollapsed ? "collapsed" : ""}`}>
        <div className="dp-sidebar-brand">
          <div className="dp-brand-logo">
            <img src={logoImage} alt="Logo" className="dp-logo-element" />
          </div>
          {!isSidebarCollapsed && (
            <div className="dp-brand-text">
              <span className="dp-brand-title">INKAI PASURUAN</span>
              <span className="dp-brand-subtitle">App Manajemen</span>
            </div>
          )}
        </div>

        <nav className="dp-sidebar-nav">
          {menuCategories.map((category) => {
            const items = MENU_ALL.filter((item) => item.category === category);
            if (items.length === 0) return null;

            return (
              <div key={category} className="dp-nav-category-group">
                {!isSidebarCollapsed && <div className="dp-nav-category-title">{category}</div>}
                <ul className="dp-nav-list">
                  {items.map((item) => (
                    <li key={item.id} className="dp-nav-item">
                      <button
                        className={`dp-nav-btn ${activeMenu === item.id ? "active" : ""}`}
                        onClick={() => {
                          setActiveMenu(item.id);
                          setSearchQuery("");
                        }}
                        title={item.label}
                      >
                        <span className="dp-nav-icon">
                          <SidebarIcon name={item.id} />
                        </span>
                        {!isSidebarCollapsed && <span className="dp-nav-label">{item.label}</span>}
                      </button>
                    </li>
                  ))}
                </ul>
              </div>
            );
          })}
        </nav>

        <div className="dp-sidebar-footer">
          <button className="dp-logout-btn" onClick={onLogout}>
            <span className="dp-nav-icon">
              <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
                <polyline points="16 17 21 12 16 7" />
                <line x1="21" y1="12" x2="9" y2="12" />
              </svg>
            </span>
            {!isSidebarCollapsed && <span className="dp-nav-label">Keluar</span>}
          </button>
        </div>
      </aside>

      {/* Main Panel Content */}
      <main className="dp-main">
        {/* Top Header Bar */}
        <header className="dp-topbar">
          <button
            className="dp-sidebar-toggle"
            onClick={() => setIsSidebarCollapsed(!isSidebarCollapsed)}
            aria-label="Toggle Sidebar"
          >
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <line x1="3" y1="12" x2="21" y2="12" />
              <line x1="3" y1="6" x2="21" y2="6" />
              <line x1="3" y1="18" x2="21" y2="18" />
            </svg>
          </button>

          <div className="dp-topbar-right">
            <div className="dp-notification-bell" title="Notifikasi" onClick={() => triggerNotification("Belum ada pengumuman push baru.")}>
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
                <path d="M13.73 21a2 2 0 0 1-3.46 0" />
              </svg>
              <span className="dp-bell-badge"></span>
            </div>

            <div className="dp-profile-info">
              <div className="dp-profile-avatar">
                <span>{(() => {
                  const parts = userName.trim().split(/\s+/);
                  if (parts.length >= 2) {
                    return (parts[0][0] + parts[1][0]).toUpperCase();
                  }
                  return parts[0] ? parts[0].substring(0, 2).toUpperCase() : "AD";
                })()}</span>
              </div>
              <div className="dp-profile-details">
                <span className="dp-profile-name">{userName}</span>
                <span className="dp-profile-role" title={`Akses: ${userRole}`}>{userPosition}</span>
              </div>
            </div>
          </div>
        </header>

        {/* Dashboard Dynamic Area */}
        <div className="dp-content-area">
          {/* ===================== PAGE: DASHBOARD ===================== */}
          {activeMenu === "dashboard" && (
            <div className="dp-dashboard-view">
              {/* Welcome Banner */}
              <div className="dp-welcome-row">
                <div className="dp-welcome-text">
                  <h1 className="dp-view-title">Dashboard</h1>
                  <p className="dp-view-subtitle">
                    Selamat datang kembali, <strong>{userName}</strong> (<i>{userPosition}</i>) 👋
                  </p>
                </div>
                <div className="dp-date-card">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <rect x="3" y="4" width="18" height="18" rx="2" ry="2" />
                    <line x1="16" y1="2" x2="16" y2="6" />
                    <line x1="8" y1="2" x2="8" y2="6" />
                    <line x1="3" y1="10" x2="21" y2="10" />
                  </svg>
                  <span>{currentDate}</span>
                </div>
              </div>

              {/* Stats Card Grid */}
              <div className="dp-stats-grid">
                <div className="dp-stat-card border-red" onClick={() => setActiveMenu("atlet")} style={{cursor: "pointer"}}>
                  <div className="dp-stat-card-main">
                    <div className="dp-stat-icon red-bg">
                      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
                        <circle cx="9" cy="7" r="4" />
                      </svg>
                    </div>
                    <div className="dp-stat-details">
                      <span className="dp-stat-label">TOTAL ATLET</span>
                      <span className="dp-stat-value">{athletes.length}</span>
                    </div>
                  </div>
                  <span className="dp-stat-desc">Data terdaftar resmi</span>
                </div>

                <div className="dp-stat-card border-blue" onClick={() => setActiveMenu("dojo")} style={{cursor: "pointer"}}>
                  <div className="dp-stat-card-main">
                    <div className="dp-stat-icon blue-bg">
                      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
                      </svg>
                    </div>
                    <div className="dp-stat-details">
                      <span className="dp-stat-label">TOTAL DOJO</span>
                      <span className="dp-stat-value">{dojos.length}</span>
                    </div>
                  </div>
                  <span className="dp-stat-desc">Dojo aktif tersebar</span>
                </div>

                <div className="dp-stat-card border-green" onClick={() => setActiveMenu("pelatih")} style={{cursor: "pointer"}}>
                  <div className="dp-stat-card-main">
                    <div className="dp-stat-icon green-bg">
                      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
                        <circle cx="8.5" cy="7" r="4" />
                      </svg>
                    </div>
                    <div className="dp-stat-details">
                      <span className="dp-stat-label">PELATIH</span>
                      <span className="dp-stat-value">{coaches.length}</span>
                    </div>
                  </div>
                  <span className="dp-stat-desc">Instruktur bersertifikat</span>
                </div>

                <div className="dp-stat-card border-orange" onClick={() => setActiveMenu("pengurus")} style={{cursor: "pointer"}}>
                  <div className="dp-stat-card-main">
                    <div className="dp-stat-icon orange-bg">
                      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
                      </svg>
                    </div>
                    <div className="dp-stat-details">
                      <span className="dp-stat-label">PENGURUS</span>
                      <span className="dp-stat-value">12</span>
                    </div>
                  </div>
                  <span className="dp-stat-desc">Pengurus aktif kab.</span>
                </div>

                <div className="dp-stat-card border-purple" onClick={() => setActiveMenu("iuranPembayaran")} style={{cursor: "pointer"}}>
                  <div className="dp-stat-card-main">
                    <div className="dp-stat-icon purple-bg">
                      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <rect x="1" y="4" width="22" height="16" rx="2" ry="2" />
                        <line x1="1" y1="10" x2="23" y2="10" />
                      </svg>
                    </div>
                    <div className="dp-stat-details">
                      <span className="dp-stat-label">IURAN BULAN INI</span>
                      <span className="dp-stat-value">Rp 600k</span>
                    </div>
                  </div>
                  <span className="dp-stat-desc">Dana iuran terkumpul</span>
                </div>

                <div className="dp-stat-card border-teal" onClick={() => setActiveMenu("iuranPembayaran")} style={{cursor: "pointer"}}>
                  <div className="dp-stat-card-main">
                    <div className="dp-stat-icon teal-bg">
                      <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                        <rect x="2" y="4" width="20" height="16" rx="2" />
                        <line x1="12" y1="4" x2="12" y2="20" />
                      </svg>
                    </div>
                    <div className="dp-stat-details">
                      <span className="dp-stat-label">TAGIHAN PENDING</span>
                      <span className="dp-stat-value">{payments.filter((p) => p.status === "Pending").length}</span>
                    </div>
                  </div>
                  <span className="dp-stat-desc">Menunggu verifikasi</span>
                </div>
              </div>

              {/* Grid split Quick Actions + Schedule / Announcements + Finance Summary */}
              <div className="dp-grid-row">
                <div className="dp-grid-col flex-3">
                  <section className="dp-card">
                    <h3 className="dp-card-title">Aksi Cepat</h3>
                    <div className="dp-quick-actions-grid">
                      <button className="dp-qa-item" onClick={openAthleteAdd}>
                        <div className="dp-qa-icon red-bg-light">
                          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="red-text">
                            <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
                            <circle cx="8.5" cy="7" r="4" />
                          </svg>
                        </div>
                        <span className="dp-qa-label">Tambah Atlet</span>
                      </button>

                      <button className="dp-qa-item" onClick={openDojoAdd}>
                        <div className="dp-qa-icon blue-bg-light">
                          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="blue-text">
                            <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
                          </svg>
                        </div>
                        <span className="dp-qa-label">Tambah Dojo</span>
                      </button>

                      <button className="dp-qa-item" onClick={() => setActiveMenu("ujianSabuk")}>
                        <div className="dp-qa-icon green-bg-light">
                          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="green-text">
                            <circle cx="12" cy="8" r="7" />
                            <polyline points="8.21 13.89 7 23 12 20 17 23 15.79 13.88" />
                          </svg>
                        </div>
                        <span className="dp-qa-label">Jadwalkan Ujian</span>
                      </button>

                      <button className="dp-qa-item" onClick={() => triggerNotification("Pengumuman push notification terkirim ke semua HP Anggota!")}>
                        <div className="dp-qa-icon orange-bg-light">
                          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="orange-text">
                            <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
                          </svg>
                        </div>
                        <span className="dp-qa-label">Buat Pengumuman</span>
                      </button>

                      <button className="dp-qa-item" onClick={() => setActiveMenu("iuranPembayaran")}>
                        <div className="dp-qa-icon purple-bg-light">
                          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="purple-text">
                            <rect x="1" y="4" width="22" height="16" rx="2" ry="2" />
                            <line x1="1" y1="10" x2="23" y2="10" />
                          </svg>
                        </div>
                        <span className="dp-qa-label">Catat Pembayaran</span>
                      </button>

                      <button className="dp-qa-item" onClick={() => setActiveMenu("laporan")}>
                        <div className="dp-qa-icon teal-bg-light">
                          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="teal-text">
                            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
                          </svg>
                        </div>
                        <span className="dp-qa-label">Laporan Bulanan</span>
                      </button>
                    </div>
                  </section>

                  {/* Near Schedule Panel */}
                  <section className="dp-card margin-top-24">
                    <div className="dp-card-header-row">
                      <h3 className="dp-card-title">Jadwal Terdekat</h3>
                      <button className="dp-card-action" onClick={() => setActiveMenu("jadwalAbsensi")}>Lihat Semua</button>
                    </div>
                    <div className="dp-schedule-list">
                      {schedules.slice(0, 2).map((sch) => (
                        <div key={sch.id} className="dp-schedule-item">
                          <div className="dp-schedule-date">
                            <span className="dp-sched-day">{sch.date.split("-")[2]}</span>
                            <span className="dp-sched-month">{monthNames[new Date(sch.date).getMonth()].slice(0, 3)}</span>
                          </div>
                          <div className="dp-schedule-info">
                            <h4 className="dp-sched-title">{sch.title}</h4>
                            <p className="dp-sched-meta">
                              <span>🕒 {sch.jam}</span>
                              <span className="dp-bullet">•</span>
                              <span>📍 {sch.dojo}</span>
                            </p>
                          </div>
                          <button className="dp-sched-btn" onClick={(e) => openAbsensi(sch, e)}>Absen</button>
                        </div>
                      ))}
                    </div>
                  </section>
                </div>

                <div className="dp-grid-col flex-2">
                  <section className="dp-card">
                    <div className="dp-card-header-row">
                      <h3 className="dp-card-title">Pengumuman Terbaru</h3>
                      <button className="dp-card-action" onClick={() => triggerNotification("Tidak ada pengumuman lama.")}>Lihat Semua</button>
                    </div>
                    <div className="dp-announcements-list">
                      <div className="dp-announcement-item">
                        <div className="dp-ann-icon orange-bg-light">
                          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="orange-text">
                            <path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9" />
                          </svg>
                        </div>
                        <div className="dp-ann-content">
                          <h4 className="dp-ann-title">Pengumuman Ujian Kenaikan Sabuk</h4>
                          <p className="dp-ann-body">
                            Pendaftaran Ujian Sabuk Semester Ganjil resmi dibuka mulai hari ini. Harap segera melengkapi formulir dan biaya administrasi.
                          </p>
                          <span className="dp-ann-time">2 jam yang lalu</span>
                        </div>
                      </div>

                      <div className="dp-announcement-item">
                        <div className="dp-ann-icon blue-bg-light">
                          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="blue-text">
                            <circle cx="12" cy="12" r="10" />
                            <line x1="12" y1="16" x2="12" y2="12" />
                            <line x1="12" y1="8" x2="12.01" y2="8" />
                          </svg>
                        </div>
                        <div className="dp-ann-content">
                          <h4 className="dp-ann-title">Latihan Bersama Pasca Lebaran</h4>
                          <p className="dp-ann-body">
                            Diinfokan kembali bahwa latihan rutin bersama seluruh dojo se-kabupaten akan kembali dilaksanakan di GOR Sasana akhir pekan ini.
                          </p>
                          <span className="dp-ann-time">1 hari yang lalu</span>
                        </div>
                      </div>
                    </div>
                  </section>

                  <section className="dp-card margin-top-24">
                    <h3 className="dp-card-title">Ringkasan Keuangan Iuran</h3>
                    <div className="dp-chart-block">
                      <div className="dp-doughnut-chart">
                        <div className="dp-doughnut-ring">
                          <div className="dp-doughnut-center">
                            <span className="dp-doughnut-percent">66%</span>
                            <span className="dp-doughnut-desc">Lunas</span>
                          </div>
                        </div>
                      </div>
                      <div className="dp-chart-legends">
                        <div className="dp-legend-item">
                          <span className="dp-legend-dot green-dot"></span>
                          <span className="dp-legend-label">Lunas</span>
                          <span className="dp-legend-value">Rp 300.000</span>
                        </div>
                        <div className="dp-legend-item">
                          <span className="dp-legend-dot orange-dot"></span>
                          <span className="dp-legend-label">Pending</span>
                          <span className="dp-legend-value">Rp 150.000</span>
                        </div>
                        <div className="dp-legend-item">
                          <span className="dp-legend-dot red-dot"></span>
                          <span className="dp-legend-label">Belum Bayar</span>
                          <span className="dp-legend-value">Rp 150.000</span>
                        </div>
                      </div>
                    </div>
                  </section>
                </div>
              </div>
            </div>
          )}

          {/* ===================== PAGE: ATLET ===================== */}
          {activeMenu === "atlet" && (
            <div className="dp-feature-view">
              <div className="dp-view-header">
                <div>
                  <h1 className="dp-view-title">Data Atlet</h1>
                  <p className="dp-view-subtitle">Dashboard › Atlet</p>
                </div>
                <button className="dp-primary-btn" onClick={openAthleteAdd}>
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <line x1="12" y1="5" x2="12" y2="19" /><line x1="5" y1="12" x2="19" y2="12" />
                  </svg>
                  <span>Tambah Atlet</span>
                </button>
              </div>

              {/* Stats Row */}
              <div className="dp-stats-mini-row">
                <div className="dp-stat-mini-card">
                  <span className="dp-sm-label">TOTAL ATLET</span>
                  <span className="dp-sm-value">{athletes.length}</span>
                </div>
                <div className="dp-stat-mini-card">
                  <span className="dp-sm-label">SABUK COKLAT</span>
                  <span className="dp-sm-value">{athletes.filter((a) => a.sabuk === "Coklat").length}</span>
                </div>
                <div className="dp-stat-mini-card">
                  <span className="dp-sm-label">SABUK HITAM</span>
                  <span className="dp-sm-value">{athletes.filter((a) => a.sabuk === "Hitam").length}</span>
                </div>
                <div className="dp-stat-mini-card">
                  <span className="dp-sm-label">AKTIF</span>
                  <span className="dp-sm-value">{athletes.filter((a) => a.status === "Aktif").length}</span>
                </div>
              </div>

              {/* Filter controls */}
              <div className="dp-filters-bar">
                <div className="dp-search-wrapper">
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <circle cx="11" cy="11" r="8" /><line x1="21" y1="21" x2="16.65" y2="16.65" />
                  </svg>
                  <input
                    type="text"
                    placeholder="Cari nama atau dojo..."
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                  />
                </div>
                <select value={filterDojo} onChange={(e) => setFilterDojo(e.target.value)}>
                  <option value="">Semua Dojo</option>
                  {dojos.map((d) => (
                    <option key={d.id} value={d.name}>{d.name}</option>
                  ))}
                </select>
              </div>

              {/* Data Table */}
              <div className="dp-table-container">
                <table className="dp-data-table">
                  <thead>
                    <tr>
                      <th>Nama Atlet</th>
                      <th>Dojo</th>
                      <th>Sabuk</th>
                      <th>Pelatih</th>
                      <th>Tanggal Masuk</th>
                      <th>Status</th>
                      <th>Aksi</th>
                    </tr>
                  </thead>
                  <tbody>
                    {filteredAthletes.map((ath) => (
                      <tr
                        key={ath.id}
                        className={`dp-table-row ${selectedAthleteId === ath.id ? "selected" : ""}`}
                        onClick={() => setSelectedAthleteId(ath.id)}
                      >
                        <td>
                          <div className="dp-table-user">
                            <div className="dp-user-avatar">{ath.avatarUrl}</div>
                            <span className="dp-user-name">{ath.name}</span>
                          </div>
                        </td>
                        <td>{ath.dojo}</td>
                        <td>
                          <span className="dp-sabuk-badge" style={{ borderLeft: `5px solid ${ath.sabukColor}` }}>
                            {ath.sabuk} ({ath.sabukLabel})
                          </span>
                        </td>
                        <td>{ath.pelatih}</td>
                        <td>{ath.tglMasuk}</td>
                        <td>
                          <span className={`dp-status-pill ${ath.status.toLowerCase()}`}>
                            {ath.status}
                          </span>
                        </td>
                        <td>
                          <div className="dp-row-actions">
                            <button className="dp-icon-btn edit" title="Edit" onClick={(e) => openAthleteEdit(ath, e)}>
                              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                                <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
                                <path d="M18.5 2.5a2.121 2.121 0 1 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
                              </svg>
                            </button>
                            <button className="dp-icon-btn delete" title="Hapus" onClick={(e) => deleteAthlete(ath.id, e)}>
                              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                                <polyline points="3 6 5 6 21 6" />
                                <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" />
                              </svg>
                            </button>
                          </div>
                        </td>
                      </tr>
                    ))}
                    {filteredAthletes.length === 0 && (
                      <tr>
                        <td colSpan={7} className="dp-table-empty">Belum ada data atlet yang cocok.</td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>

              {/* Detailed panel */}
              {selectedAthlete && (
                <div className="dp-detail-panel margin-top-24">
                  <div className="dp-dp-header">
                    <h3 className="dp-dp-title">Detail Profil: <strong>{selectedAthlete.name}</strong></h3>
                    <button className="dp-dp-close" onClick={() => setSelectedAthleteId(null)}>Tutup Detail</button>
                  </div>
                  <div className="dp-dp-tabs">
                    <button className={`dp-dp-tab ${athleteTab === "bio" ? "active" : ""}`} onClick={() => setAthleteTab("bio")}>Biodata Diri</button>
                    <button className={`dp-dp-tab ${athleteTab === "ortu" ? "active" : ""}`} onClick={() => setAthleteTab("ortu")}>Orang Tua</button>
                    <button className={`dp-dp-tab ${athleteTab === "medis" ? "active" : ""}`} onClick={() => setAthleteTab("medis")}>Riwayat Medis</button>
                  </div>

                  <div className="dp-dp-content">
                    {athleteTab === "bio" && (
                      <div className="dp-detail-grid">
                        <div className="dp-dg-item"><span className="dg-lbl">Tempat/Tgl Lahir:</span><span className="dg-val">{selectedAthlete.profile.tempatTanggalLahir}</span></div>
                        <div className="dp-dg-item"><span className="dg-lbl">Jenis Kelamin:</span><span className="dg-val">{selectedAthlete.profile.jenisKelamin}</span></div>
                        <div className="dp-dg-item"><span className="dg-lbl">Golongan Darah:</span><span className="dg-val">{selectedAthlete.profile.golonganDarah}</span></div>
                        <div className="dp-dg-item"><span className="dg-lbl">No. HP:</span><span className="dg-val">{selectedAthlete.profile.noHp}</span></div>
                        <div className="dp-dg-item"><span className="dg-lbl">Email:</span><span className="dg-val">{selectedAthlete.profile.email}</span></div>
                        <div className="dp-dg-item"><span className="dg-lbl">Sekolah:</span><span className="dg-val">{selectedAthlete.profile.sekolah}</span></div>
                        <div className="dp-dg-item full-width"><span className="dg-lbl">Alamat:</span><span className="dg-val">{selectedAthlete.profile.alamat}</span></div>
                      </div>
                    )}
                    {athleteTab === "ortu" && (
                      <div className="dp-detail-grid">
                        <div className="dp-dg-item"><span className="dg-lbl">Nama Ayah:</span><span className="dg-val">{selectedAthlete.profile.ayah}</span></div>
                        <div className="dp-dg-item"><span className="dg-lbl">Nama Ibu:</span><span className="dg-val">{selectedAthlete.profile.ibu}</span></div>
                        <div className="dp-dg-item"><span className="dg-lbl">Email Orang Tua:</span><span className="dg-val">{selectedAthlete.profile.emailOrtu}</span></div>
                        <div className="dp-dg-item"><span className="dg-lbl">Kontak Darurat:</span><span className="dg-val">{selectedAthlete.profile.kontakDaruratNama} ({selectedAthlete.profile.kontakDaruratHubungan})</span></div>
                        <div className="dp-dg-item"><span className="dg-lbl">HP Darurat:</span><span className="dg-val">{selectedAthlete.profile.kontakDaruratHp}</span></div>
                      </div>
                    )}
                    {athleteTab === "medis" && (
                      <div className="dp-detail-grid">
                        <div className="dp-dg-item full-width"><span className="dg-lbl">Riwayat Alergi:</span><span className="dg-val text-red">{selectedAthlete.profile.alergi}</span></div>
                        <div className="dp-dg-item full-width"><span className="dg-lbl">Riwayat Cedera:</span><span className="dg-val text-orange">{selectedAthlete.profile.riwayatCedera}</span></div>
                      </div>
                    )}
                  </div>
                </div>
              )}
            </div>
          )}

          {/* ===================== PAGE: DOJO ===================== */}
          {activeMenu === "dojo" && (
            <div className="dp-feature-view">
              <div className="dp-view-header">
                <div>
                  <h1 className="dp-view-title">Dojo Pasuruan</h1>
                  <p className="dp-view-subtitle">Dashboard › Dojo</p>
                </div>
                <button className="dp-primary-btn" onClick={openDojoAdd}>
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <line x1="12" y1="5" x2="12" y2="19" /><line x1="5" y1="12" x2="19" y2="12" />
                  </svg>
                  <span>Tambah Dojo</span>
                </button>
              </div>

              {/* Table */}
              <div className="dp-table-container">
                <table className="dp-data-table">
                  <thead>
                    <tr>
                      <th>Nama Dojo</th>
                      <th>Kota / Wilayah</th>
                      <th>Ketua Dojo</th>
                      <th>Jumlah Pelatih</th>
                      <th>Jumlah Atlet</th>
                      <th>Status</th>
                      <th>Aksi</th>
                    </tr>
                  </thead>
                  <tbody>
                    {filteredDojos.map((doj) => (
                      <tr
                        key={doj.id}
                        className={`dp-table-row ${selectedDojoId === doj.id ? "selected" : ""}`}
                        onClick={() => setSelectedDojoId(doj.id)}
                      >
                        <td>
                          <strong>{doj.name}</strong>
                        </td>
                        <td>{doj.lokasiLabel}</td>
                        <td>{doj.pengurus}</td>
                        <td>{doj.jumlahPelatih} Pelatih</td>
                        <td>{doj.jumlahAtlet || athletes.filter((a) => a.dojo === doj.name).length} Atlet</td>
                        <td>
                          <span className={`dp-status-pill ${doj.status.toLowerCase()}`}>
                            {doj.status}
                          </span>
                        </td>
                        <td>
                          <div className="dp-row-actions">
                            <button className="dp-icon-btn edit" title="Edit" onClick={(e) => openDojoEdit(doj, e)}>
                              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                                <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
                                <path d="M18.5 2.5a2.121 2.121 0 1 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
                              </svg>
                            </button>
                            <button className="dp-icon-btn delete" title="Hapus" onClick={(e) => deleteDojo(doj.id, e)}>
                              <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                                <polyline points="3 6 5 6 21 6" />
                                <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" />
                              </svg>
                            </button>
                          </div>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              {/* Detail dojo */}
              {selectedDojo && (
                <div className="dp-detail-panel margin-top-24">
                  <div className="dp-dp-header">
                    <h3 className="dp-dp-title">Rincian Informasi Dojo: <strong>{selectedDojo.name}</strong></h3>
                    <button className="dp-dp-close" onClick={() => setSelectedDojoId(null)}>Tutup Detail</button>
                  </div>
                  <div className="dp-dp-content">
                    <div className="dp-detail-grid">
                      <div className="dp-dg-item"><span className="dg-lbl">Nama Singkat:</span><span className="dg-val">{selectedDojo.summary.namaSingkat}</span></div>
                      <div className="dp-dg-item"><span className="dg-lbl">Tahun Berdiri:</span><span className="dg-val">{selectedDojo.summary.tahunBerdiri}</span></div>
                      <div className="dp-dg-item"><span className="dg-lbl">Ketua Dojo:</span><span className="dg-val">{selectedDojo.summary.ketua}</span></div>
                      <div className="dp-dg-item"><span className="dg-lbl">Sekretaris:</span><span className="dg-val">{selectedDojo.summary.sekretaris}</span></div>
                      <div className="dp-dg-item"><span className="dg-lbl">Bendahara:</span><span className="dg-val">{selectedDojo.summary.bendahara}</span></div>
                      <div className="dp-dg-item"><span className="dg-lbl">Telepon:</span><span className="dg-val">{selectedDojo.summary.telepon}</span></div>
                      <div className="dp-dg-item"><span className="dg-lbl">Email:</span><span className="dg-val">{selectedDojo.summary.email}</span></div>
                      <div className="dp-dg-item"><span className="dg-lbl">Jadwal Aktif:</span><span className="dg-val">{selectedDojo.summary.jadwalAktif} Sesi/Minggu</span></div>
                      <div className="dp-dg-item full-width"><span className="dg-lbl">Alamat Lengkap:</span><span className="dg-val">{selectedDojo.summary.alamat}</span></div>
                    </div>
                  </div>
                </div>
              )}
            </div>
          )}

          {/* ===================== PAGE: PELATIH ===================== */}
          {activeMenu === "pelatih" && (
            <div className="dp-feature-view">
              <div className="dp-view-header">
                <div>
                  <h1 className="dp-view-title">Pelatih & Instruktur</h1>
                  <p className="dp-view-subtitle">Dashboard › Pelatih</p>
                </div>
              </div>

              <div className="dp-table-container">
                <table className="dp-data-table">
                  <thead>
                    <tr>
                      <th>Nama Pelatih</th>
                      <th>Sabuk / Tingkatan</th>
                      <th>Dojo Utama</th>
                      <th>Kontak Handphone</th>
                      <th>Status</th>
                    </tr>
                  </thead>
                  <tbody>
                    {coaches.map((c) => (
                      <tr key={c.id}>
                        <td><strong>{c.name}</strong></td>
                        <td>{c.sabuk}</td>
                        <td>{c.dojo}</td>
                        <td>{c.noHp}</td>
                        <td><span className="dp-status-pill aktif">{c.status}</span></td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {/* ===================== PAGE: PENGURUS ===================== */}
          {activeMenu === "pengurus" && (
            <div className="dp-feature-view">
              <div className="dp-view-header">
                <div>
                  <h1 className="dp-view-title">Pengurus Cabang INKAI</h1>
                  <p className="dp-view-subtitle">Dashboard › Pengurus</p>
                </div>
              </div>

              <div className="dp-table-container">
                <table className="dp-data-table">
                  <thead>
                    <tr>
                      <th>Nama Pengurus</th>
                      <th>Jabatan</th>
                      <th>Masa Bakti</th>
                      <th>Status</th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr>
                      <td><strong>Ir. Bambang Wijaya, M.T.</strong></td>
                      <td>Ketua Umum Cabang</td>
                      <td>2024 - 2028</td>
                      <td><span className="dp-status-pill aktif">Aktif</span></td>
                    </tr>
                    <tr>
                      <td><strong>Rudi Hartono, S.H.</strong></td>
                      <td>Sekretaris Umum</td>
                      <td>2024 - 2028</td>
                      <td><span className="dp-status-pill aktif">Aktif</span></td>
                    </tr>
                    <tr>
                      <td><strong>Lilis Indrawati, S.E.</strong></td>
                      <td>Bendahara Umum</td>
                      <td>2024 - 2028</td>
                      <td><span className="dp-status-pill aktif">Aktif</span></td>
                    </tr>
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {/* ===================== HIGH-FIDELITY PORT: JADWAL & ABSENSI (AS IN FLUTTER) ===================== */}
          {activeMenu === "jadwalAbsensi" && (
            <div className="dp-feature-view">
              {/* Dynamic Header */}
              <div className="dp-view-header">
                <div>
                  <h1 className="dp-view-title">Jadwal & Absensi</h1>
                  <p className="dp-view-subtitle">Dashboard › Aktivitas › Jadwal & Absensi</p>
                </div>
                <button className="dp-primary-btn" onClick={openScheduleAdd}>
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <line x1="12" y1="5" x2="12" y2="19" /><line x1="5" y1="12" x2="19" y2="12" />
                  </svg>
                  <span>Tambah Jadwal</span>
                </button>
              </div>

              {/* Countdown Upcoming Banner */}
              {nextUpcoming && (
                <div className="dp-sched-countdown-banner">
                  <div className="countdown-decor">⏰</div>
                  <div className="countdown-info-col">
                    <span className="countdown-tag-lbl">ACARA TERDEKAT</span>
                    <h4 className="countdown-event-title">{nextUpcoming.title} ({nextUpcoming.type})</h4>
                    <p className="countdown-event-meta">
                      📍 {nextUpcoming.dojo} • 🕒 {nextUpcoming.jam} • 🗓️ {nextUpcoming.hari}, {nextUpcoming.date}
                    </p>
                  </div>
                  <div className="countdown-timer-box">
                    <span className="timer-lbl">Segera Dimulai</span>
                    <span className="timer-countdown-val">Tercatat Aktif</span>
                  </div>
                </div>
              )}

              {/* Split layout: Month Calendar Grid + Filter + Agenda Events */}
              <div className="dp-grid-row margin-top-24">
                {/* Left Column: High-Fidelity Month Calendar */}
                <div className="dp-grid-col flex-2">
                  <div className="dp-card calendar-card">
                    {/* Calendar Month Selector Header */}
                    <div className="calendar-header-row">
                      <h3 className="calendar-title-txt">
                        {monthNames[calendarMonth]} {calendarYear}
                      </h3>
                      <div className="calendar-nav-buttons">
                        <button className="cal-nav-btn" onClick={handlePrevMonth}>◀</button>
                        <button className="cal-nav-btn curr" onClick={() => {
                          setCalendarMonth(today.getMonth());
                          setCalendarYear(today.getFullYear());
                          setSelectedCalendarDate(
                            `${today.getFullYear()}-${String(today.getMonth() + 1).padStart(2, "0")}-${String(today.getDate()).padStart(2, "0")}`
                          );
                        }}>Bulan Ini</button>
                        <button className="cal-nav-btn" onClick={handleNextMonth}>▶</button>
                      </div>
                    </div>

                    {/* Calendar Weekday Names Row */}
                    <div className="calendar-weekdays-row">
                      <span>Min</span><span>Sen</span><span>Sel</span><span>Rab</span><span>Kam</span><span>Jum</span><span>Sab</span>
                    </div>

                    {/* Calendar Days grid */}
                    <div className="calendar-days-grid">
                      {buildCalendarDays().map((dayNum, cellIdx) => {
                        if (dayNum === null) {
                          return <div key={`empty-${cellIdx}`} className="cal-day-cell empty"></div>;
                        }

                        const dayStr = `${calendarYear}-${String(calendarMonth + 1).padStart(2, "0")}-${String(dayNum).padStart(2, "0")}`;
                        const dayEvents = getEventsForDay(dayNum);
                        const isSelected = selectedCalendarDate === dayStr;
                        const isCurrentToday =
                          today.getDate() === dayNum &&
                          today.getMonth() === calendarMonth &&
                          today.getFullYear() === calendarYear;

                        // Star status indicator
                        const hasLatihan = dayEvents.some(e => e.type === "Latihan");
                        const hasUjian = dayEvents.some(e => e.type === "Ujian");
                        const hasKejuaraan = dayEvents.some(e => e.type === "Kejuaraan");

                        return (
                          <div
                            key={`day-${dayNum}`}
                            className={`cal-day-cell ${isSelected ? "selected" : ""} ${isCurrentToday ? "today" : ""}`}
                            onClick={() => setSelectedCalendarDate(dayStr)}
                          >
                            <span className="day-number-txt">{dayNum}</span>
                            <div className="day-indicators-dot-row">
                              {hasLatihan && <span className="dot-indicator green"></span>}
                              {hasUjian && <span className="dot-indicator red"></span>}
                              {hasKejuaraan && <span className="dot-indicator blue"></span>}
                            </div>
                          </div>
                        );
                      })}
                    </div>
                    <div className="calendar-legend-hint">
                      <span className="hint-item"><span className="legend-dot green"></span> Latihan</span>
                      <span className="hint-item"><span className="legend-dot red"></span> Ujian</span>
                      <span className="hint-item"><span className="legend-dot blue"></span> Kejuaraan</span>
                      <p className="hint-star-help">⭐ Ketuk tanggal berbintik untuk melihat agenda latihan & absensi</p>
                    </div>
                  </div>
                </div>

                {/* Right Column: Interactive Schedule Filter Chips & Activity Cards */}
                <div className="dp-grid-col flex-3">
                  {/* Category filter Chips */}
                  <div className="dp-card filter-agenda-card">
                    <h3 className="dp-card-title">Filter Kategori Jadwal</h3>
                    <div className="cal-filter-chips-row margin-top-24">
                      {["Semua", "Latihan", "Ujian", "Kejuaraan"].map((typeLabel) => {
                        const isChipSelected = scheduleFilterType === typeLabel;
                        return (
                          <button
                            key={typeLabel}
                            className={`cal-filter-chip ${isChipSelected ? "active" : ""}`}
                            onClick={() => setScheduleFilterType(typeLabel)}
                          >
                            {typeLabel}
                          </button>
                        );
                      })}
                    </div>
                  </div>

                  {/* Dynamic Day Agenda List */}
                  <div className="dp-card margin-top-24">
                    <div className="dp-card-header-row">
                      <h3 className="dp-card-title">
                        Agenda Kegiatan: <strong>{selectedCalendarDate}</strong>
                      </h3>
                      <span className="cal-selected-meta-badge">
                        {schedules.filter(s => s.date === selectedCalendarDate).length} Kegiatan
                      </span>
                    </div>

                    <div className="cal-agenda-list margin-top-24">
                      {schedules.filter((s) => {
                        const isSameDate = s.date === selectedCalendarDate;
                        const isSameType = scheduleFilterType === "Semua" ? true : s.type === scheduleFilterType;
                        return isSameDate && isSameType;
                      }).map((event) => (
                        <div key={event.id} className={`cal-agenda-activity-card ${event.type.toLowerCase()}`}>
                          <div className="agenda-card-border-stripe"></div>
                          <div className="agenda-card-content">
                            <div className="agenda-card-header">
                              <h4 className="agenda-card-title-val">{event.title}</h4>
                              <span className={`agenda-type-badge-pill ${event.type.toLowerCase()}`}>{event.type}</span>
                            </div>
                            {event.desc && <p className="agenda-card-desc">{event.desc}</p>}
                            <div className="agenda-card-details-grid">
                              <span>🕒 {event.jam}</span>
                              <span>📍 {event.dojo}</span>
                              <span>🥋 Pelatih: {event.pelatih}</span>
                            </div>
                            <div className="agenda-card-actions-row">
                              <button className="dp-primary-btn mini" onClick={(e) => openAbsensi(event, e)}>
                                Isi Absensi Kehadiran
                              </button>
                              <div className="agenda-icon-group">
                                <button className="dp-icon-btn edit" onClick={(e) => openScheduleEdit(event, e)}>✏️</button>
                                <button className="dp-icon-btn delete" onClick={(e) => deleteSchedule(event.id, e)}>🗑️</button>
                              </div>
                            </div>
                          </div>
                        </div>
                      ))}

                      {schedules.filter((s) => {
                        const isSameDate = s.date === selectedCalendarDate;
                        const isSameType = scheduleFilterType === "Semua" ? true : s.type === scheduleFilterType;
                        return isSameDate && isSameType;
                      }).length === 0 && (
                        <div className="cal-agenda-empty-state">
                          <span className="empty-icon">📅</span>
                          <h4>Tidak ada agenda latihan/kegiatan</h4>
                          <p>Silakan pilih tanggal lain pada kalender atau buat jadwal baru untuk tanggal ini.</p>
                          <button className="dp-secondary-btn" onClick={openScheduleAdd}>
                            Tambah Jadwal Pada Tanggal Ini
                          </button>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              </div>
            </div>
          )}

          {/* ===================== HIGH-FIDELITY PORT: UJIAN SABUK (AS IN FLUTTER) ===================== */}
          {activeMenu === "ujianSabuk" && (
            <div className="dp-feature-view">
              {/* Dynamic Header */}
              <div className="dp-view-header">
                <div>
                  <h1 className="dp-view-title">Ujian Kenaikan Sabuk</h1>
                  <p className="dp-view-subtitle">Dashboard › Aktivitas › Ujian Sabuk</p>
                </div>
                <div className="dp-header-buttons-row">
                  <button className="dp-secondary-btn" onClick={() => downloadReport("Rekapitulasi_Hasil_Ujian")}>
                    Unduh Rekap Ujian
                  </button>
                  <button className="dp-primary-btn" onClick={() => triggerNotification("Modal Sesi Ujian baru dipicu!")}>
                    Jadwalkan Sesi Ujian
                  </button>
                </div>
              </div>

              {/* High-Fidelity Stats Row Cards */}
              <div className="dp-stats-mini-row">
                <div className="dp-stat-mini-card status-red-theme">
                  <div className="mini-card-icon-col red">🏆</div>
                  <div className="mini-card-val-col">
                    <span className="dp-sm-label">SESI UJIAN</span>
                    <span className="dp-sm-value">{sessions.length} Sesi</span>
                  </div>
                </div>
                <div className="dp-stat-mini-card status-blue-theme">
                  <div className="mini-card-icon-col blue">👥</div>
                  <div className="mini-card-val-col">
                    <span className="dp-sm-label">TOTAL PESERTA</span>
                    <span className="dp-sm-value">
                      {sessions.reduce((acc, s) => acc + s.participants.length, 0)} Atlet
                    </span>
                  </div>
                </div>
                <div className="dp-stat-mini-card status-green-theme">
                  <div className="mini-card-icon-col green">✔️</div>
                  <div className="mini-card-val-col">
                    <span className="dp-sm-label">LULUS UJIAN</span>
                    <span className="dp-sm-value">
                      {sessions.reduce((acc, s) => acc + s.participants.filter(p => p.result === "Lulus" || p.result === "Kenaikan 2 Tingkat").length, 0)} Atlet
                    </span>
                  </div>
                </div>
                <div className="dp-stat-mini-card status-purple-theme">
                  <div className="mini-card-icon-col purple">⭐</div>
                  <div className="mini-card-val-col">
                    <span className="dp-sm-label">KENAIKAN 2 TINGKAT</span>
                    <span className="dp-sm-value">
                      {sessions.reduce((acc, s) => acc + s.participants.filter(p => p.result === "Kenaikan 2 Tingkat").length, 0)} Atlet
                    </span>
                  </div>
                </div>
              </div>

              {/* TabBar selector matching Flutter's TabBar */}
              <div className="exam-custom-tabbar">
                <button
                  className={`exam-tab-btn ${beltExamTab === "sesi" ? "active" : ""}`}
                  onClick={() => setBeltExamTab("sesi")}
                >
                  Sesi Ujian & Detail
                </button>
                <button
                  className={`exam-tab-btn ${beltExamTab === "peserta" ? "active" : ""}`}
                  onClick={() => setBeltExamTab("peserta")}
                >
                  Peserta & Hasil Ujian
                </button>
                <button
                  className={`exam-tab-btn ${beltExamTab === "kenaikan2" ? "active" : ""}`}
                  onClick={() => setBeltExamTab("kenaikan2")}
                >
                  🌟 Kenaikan 2 Tingkat (Double Skip)
                </button>
              </div>

              {/* TAB CONTENT: SESI UJIAN (SPLIT MASTER-DETAIL LAYOUT) */}
              {beltExamTab === "sesi" && (
                <div className="dp-grid-row margin-top-24">
                  {/* Left Column: Sesi Ujian List */}
                  <div className="dp-grid-col flex-2">
                    <div className="dp-card exam-sessions-list-card">
                      <h3 className="dp-card-title">Daftar Sesi Ujian</h3>
                      <div className="exam-sessions-list-container margin-top-24">
                        {sessions.map((session) => {
                          const isSelected = selectedSessionId === session.id;
                          return (
                            <div
                              key={session.id}
                              className={`exam-session-row-item ${isSelected ? "selected" : ""}`}
                              onClick={() => setSelectedSessionId(session.id)}
                            >
                              <div className="session-item-icon">🏆</div>
                              <div className="session-item-info">
                                <h4 className="session-title-val">{session.title}</h4>
                                <p className="session-subtitle-meta">
                                  {session.dojo} • {session.tanggal}
                                </p>
                              </div>
                              <span className={`dp-status-pill ${session.status.toLowerCase()}`}>
                                {session.status}
                              </span>
                            </div>
                          );
                        })}
                      </div>
                    </div>
                  </div>

                  {/* Right Column: Selected Session Active Details */}
                  <div className="dp-grid-col flex-3">
                    {activeSession ? (
                      <div className="dp-card active-session-detail-card">
                        <div className="active-session-header-row">
                          <div>
                            <span className="session-active-id-badge">SESSION ID: {activeSession.id}</span>
                            <h3 className="session-active-title-txt">{activeSession.title}</h3>
                          </div>
                          <span className={`dp-status-pill large ${activeSession.status.toLowerCase()}`}>
                            {activeSession.status}
                          </span>
                        </div>

                        {/* Event metadata details card */}
                        <div className="session-active-metadata-panel margin-top-24">
                          <div className="meta-grid-item"><span>📍 DOJO:</span><strong>{activeSession.dojo}</strong></div>
                          <div className="meta-grid-item"><span>🗓️ TANGGAL:</span><strong>{activeSession.tanggal}</strong></div>
                          <div className="meta-grid-item"><span>🕒 WAKTU:</span><strong>{activeSession.waktu}</strong></div>
                          <div className="meta-grid-item"><span>🥋 PELATIH UTAMA:</span><strong>{activeSession.pelatih}</strong></div>
                        </div>

                        {/* Roster counts summary row */}
                        <div className="session-roster-summary-row margin-top-24">
                          <div className="roster-stat-pill"><span>Total Peserta:</span><strong>{activeSession.participants.length}</strong></div>
                          <div className="roster-stat-pill green"><span>Lulus:</span><strong>{activeSession.participants.filter(p => p.result === "Lulus" || p.result === "Kenaikan 2 Tingkat").length}</strong></div>
                          <div className="roster-stat-pill purple"><span>2 Tingkat:</span><strong>{activeSession.participants.filter(p => p.result === "Kenaikan 2 Tingkat").length}</strong></div>
                        </div>

                        {/* Candidate participant list */}
                        <h4 className="session-candidate-header-txt margin-top-24">Daftar Anggota / Calon Naik Sabuk</h4>
                        <div className="session-candidates-container margin-top-16">
                          {activeSession.participants.map((p) => (
                            <div key={p.athleteId} className="session-candidate-item-card">
                              <div className="candidate-info-col">
                                <span className="candidate-name-txt">{p.athleteName}</span>
                                <span className="candidate-belt-route">
                                  Sabuk {p.sabukAwal} ➡️ Target Sabuk {p.sabukTarget}
                                </span>
                              </div>
                              <div className="candidate-action-col">
                                <span className={`candidate-result-badge-pill ${p.result.toLowerCase().replace(/ /g, "")}`}>
                                  {p.result}
                                </span>
                                {activeSession.status !== "Selesai" && (
                                  <select
                                    value={p.result}
                                    onChange={(e) => verifyExamResult(activeSession.id, p.athleteId, e.target.value as any)}
                                    className="candidate-result-select"
                                  >
                                    <option value="Belum Ujian">Belum Ujian</option>
                                    <option value="Lulus">Lulus</option>
                                    <option value="Kenaikan 2 Tingkat">Lulus Kenaikan 2 Tingkat</option>
                                    <option value="Mengulang">Mengulang/Remidi</option>
                                  </select>
                                )}
                              </div>
                            </div>
                          ))}
                        </div>
                      </div>
                    ) : (
                      <div className="dp-card empty-panel-card">
                        <p>Silakan pilih sesi ujian pada daftar di sebelah kiri untuk melihat detail rincian agenda.</p>
                      </div>
                    )}
                  </div>
                </div>
              )}

              {/* TAB CONTENT: PESERTA & HASIL (CONSOLIDATED ROSTER REGISTRY TABLE) */}
              {beltExamTab === "peserta" && (
                <div className="dp-card margin-top-24">
                  <div className="dp-card-header-row">
                    <h3 className="dp-card-title">Daftar Seluruh Peserta Ujian Sabuk</h3>
                    <div className="dp-search-wrapper exam-search-col">
                      <input
                        type="text"
                        placeholder="Cari nama peserta, dojo, atau sesi..."
                        value={examSearchQuery}
                        onChange={(e) => setExamSearchQuery(e.target.value)}
                      />
                    </div>
                  </div>

                  <div className="dp-table-container margin-top-24">
                    <table className="dp-data-table">
                      <thead>
                        <tr>
                          <th>Nama Atlet</th>
                          <th>Sesi Ujian</th>
                          <th>Dojo Asal</th>
                          <th>Rute Sabuk (Awal ➡️ Target)</th>
                          <th>Hasil Ujian</th>
                        </tr>
                      </thead>
                      <tbody>
                        {filteredExamParticipants.map((p, idx) => (
                          <tr key={`${p.athleteId}-${p.sessionId}-${idx}`}>
                            <td><strong>{p.athleteName}</strong></td>
                            <td>{p.sessionTitle}</td>
                            <td>{p.dojo}</td>
                            <td>
                              <span className="exam-belt-flow-tag">
                                Sabuk {p.sabukAwal} ➡️ {p.sabukTarget}
                              </span>
                            </td>
                            <td>
                              <span className={`candidate-result-badge-pill ${p.result.toLowerCase().replace(/ /g, "")}`}>
                                {p.result}
                              </span>
                            </td>
                          </tr>
                        ))}
                        {filteredExamParticipants.length === 0 && (
                          <tr>
                            <td colSpan={5} className="dp-table-empty">Belum ada data peserta ujian yang cocok.</td>
                          </tr>
                        )}
                      </tbody>
                    </table>
                  </div>
                </div>
              )}

              {/* TAB CONTENT: KENAIKAN 2 TINGKAT (DOUBLE Skip Skip skip PROMOTIONS) */}
              {beltExamTab === "kenaikan2" && (
                <div className="dp-card margin-top-24 double-promotion-golden-container">
                  <div className="double-skip-showcase-header">
                    <span className="showcase-crown">👑</span>
                    <h3 className="showcase-title">Pencapaian Kenaikan 2 Tingkat (Double Skip)</h3>
                    <p className="showcase-subtitle">
                      Daftar atlet karate berbakat yang berprestasi luar biasa melompati dua tingkatan sabuk sekaligus pada sidang ujian komisi teknis.
                    </p>
                  </div>

                  <div className="double-skip-atlets-grid margin-top-24">
                    {doublePromotionParticipants.map((p, idx) => (
                      <div key={`double-${p.athleteId}-${idx}`} className="double-skip-atlet-card">
                        <div className="star-celebrate-decor">⭐</div>
                        <div className="skip-atlet-details">
                          <h4 className="skip-atlet-name">{p.athleteName}</h4>
                          <span className="skip-atlet-dojo">📍 {p.dojo}</span>
                          <div className="skip-belt-panel">
                            <span className="belt-old">{p.sabukAwal}</span>
                            <span className="belt-arrow">⚡ Lompat Ke ⚡</span>
                            <span className="belt-new">{p.sabukTarget}</span>
                          </div>
                          <p className="skip-earned-session">Diperoleh pada: <strong>{p.sessionTitle}</strong></p>
                        </div>
                      </div>
                    ))}

                    {doublePromotionParticipants.length === 0 && (
                      <div className="skip-empty-state">
                        <p>Belum ada atlet yang tercatat meraih akselerasi kenaikan 2 tingkat pada riwayat sesi ujian.</p>
                      </div>
                    )}
                  </div>
                </div>
              )}
            </div>
          )}

          {/* ===================== PAGE: IURAN & PEMBAYARAN ===================== */}
          {activeMenu === "iuranPembayaran" && (
            <div className="dp-feature-view">
              <div className="dp-view-header">
                <div>
                  <h1 className="dp-view-title">Pencatatan Iuran Bulanan</h1>
                  <p className="dp-view-subtitle">Keuangan › Iuran & Pembayaran</p>
                </div>
                <button className="dp-primary-btn" onClick={() => triggerNotification("Tagihan iuran bulan ini berhasil dipicu untuk semua anggota!")}>
                  <span>Picu Tagihan Bulanan</span>
                </button>
              </div>

              <div className="dp-table-container">
                <table className="dp-data-table">
                  <thead>
                    <tr>
                      <th>Nama Atlet</th>
                      <th>Dojo Asal</th>
                      <th>Bulan Tagihan</th>
                      <th>Jumlah Tagihan</th>
                      <th>Tanggal Pembayaran</th>
                      <th>Status Bayar</th>
                      <th>Aksi Verifikasi</th>
                    </tr>
                  </thead>
                  <tbody>
                    {payments.map((pay) => (
                      <tr key={pay.id}>
                        <td><strong>{pay.atletName}</strong></td>
                        <td>{pay.dojo}</td>
                        <td>{pay.bulan}</td>
                        <td>{pay.jumlah}</td>
                        <td>{pay.tanggal}</td>
                        <td>
                          <span className={`dp-status-pill ${pay.status.toLowerCase().replace(" ", "")}`}>
                            {pay.status}
                          </span>
                        </td>
                        <td>
                          {pay.status === "Pending" ? (
                            <button className="dp-primary-btn mini green" onClick={() => verifyPayment(pay.id)}>
                              Verifikasi Lunas
                            </button>
                          ) : pay.status === "Lunas" ? (
                            <span className="text-green font-bold">Terverifikasi</span>
                          ) : (
                            <button className="dp-primary-btn mini warning" onClick={() => triggerNotification("Pemberitahuan tagihan dikirim ke WhatsApp Orang Tua!")}>
                              Tagih WA
                            </button>
                          )}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {/* ===================== PAGE: LAPORAN ===================== */}
          {activeMenu === "laporan" && (
            <div className="dp-feature-view">
              <div className="dp-view-header">
                <div>
                  <h1 className="dp-view-title">Pusat Laporan & Ekspor Data</h1>
                  <p className="dp-view-subtitle">Laporan › Ekspor Data</p>
                </div>
              </div>

              <div className="dp-report-cards-grid">
                <div className="dp-report-card">
                  <div className="report-card-top">
                    <h4>Laporan Rekapitulasi Atlet</h4>
                    <p>Unduh seluruh data biodata atlet, pelatih, sabuk, dan status aktif cabang Kabupaten Pasuruan.</p>
                  </div>
                  <div className="report-card-actions">
                    <button
                      className="dp-primary-btn mini"
                      disabled={isDownloading !== null}
                      onClick={() => downloadReport("Rekap_Atlet_INKAI_Pasuruan")}
                    >
                      {isDownloading === "Rekap_Atlet_INKAI_Pasuruan" ? "Mengunduh..." : "Unduh Excel"}
                    </button>
                  </div>
                </div>

                <div className="dp-report-card">
                  <div className="report-card-top">
                    <h4>Laporan Keuangan & Iuran</h4>
                    <p>Rekapitulasi keuangan iuran bulanan dari seluruh dojo beserta rincian lunas dan tunggakan.</p>
                  </div>
                  <div className="report-card-actions">
                    <button
                      className="dp-primary-btn mini"
                      disabled={isDownloading !== null}
                      onClick={() => downloadReport("Laporan_Keuangan_Iuran")}
                    >
                      {isDownloading === "Laporan_Keuangan_Iuran" ? "Mengunduh..." : "Unduh PDF"}
                    </button>
                  </div>
                </div>

                <div className="dp-report-card">
                  <div className="report-card-top">
                    <h4>Laporan Kehadiran & Absensi</h4>
                    <p>Rincian absensi kehadiran atlet di setiap sesi latihan masing-masing dojo Pasuruan.</p>
                  </div>
                  <div className="report-card-actions">
                    <button
                      className="dp-primary-btn mini"
                      disabled={isDownloading !== null}
                      onClick={() => downloadReport("Rekap_Absensi_Latihan")}
                    >
                      {isDownloading === "Rekap_Absensi_Latihan" ? "Mengunduh..." : "Unduh Excel"}
                    </button>
                  </div>
                </div>
              </div>
            </div>
          )}

          {/* Placeholder Fallback for Settings or parent views */}
          {activeMenu === "pengaturan" && (
            <div className="dp-placeholder-view">
              <div className="dp-placeholder-icon">
                <SidebarIcon name="pengaturan" />
              </div>
              <h2 className="dp-placeholder-title">Pengaturan Sistem</h2>
              <p className="dp-placeholder-text">
                Kelola parameter operasional, webhook notifikasi OneSignal, serta masa jabatan kepengurusan di sini.
              </p>
            </div>
          )}
          {activeMenu === "manajemenUser" && (
            <div className="dp-placeholder-view">
              <div className="dp-placeholder-icon">
                <SidebarIcon name="manajemenUser" />
              </div>
              <h2 className="dp-placeholder-title">Manajemen Akun Pengguna</h2>
              <p className="dp-placeholder-text">
                Kelola hak akses untuk Administrator, Pelatih Dojo, Pengurus Cabang, serta akun Portal Orang Tua.
              </p>
            </div>
          )}
        </div>
      </main>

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
                <p style={{fontSize: "11px", color: "#636E72", margin: "4px 0 0 0"}}>{absensiScheduleTitle}</p>
              </div>
              <button className="dp-modal-close-btn" onClick={() => setIsAbsensiModalOpen(false)}>×</button>
            </div>
            <div className="dp-form-body">
              <div className="dp-absensi-list">
                {athletes.filter(a => schedules.find(s => s.title === absensiScheduleTitle)?.dojo === a.dojo).map((ath) => (
                  <div key={ath.id} className="dp-absensi-row-item">
                    <span className="ath-name">{ath.name}</span>
                    <input
                      type="checkbox"
                      checked={!!absensiChecklist[ath.id]}
                      onChange={(e) =>
                        setAbsensiChecklist({
                          ...absensiChecklist,
                          [ath.id]: e.target.checked,
                        })
                      }
                    />
                  </div>
                ))}
                {athletes.filter(a => schedules.find(s => s.title === absensiScheduleTitle)?.dojo === a.dojo).length === 0 && (
                  <p style={{textAlign: "center", padding: "20px 0", color: "#B2BEC3", fontSize: "12px"}}>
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
    </div>
  );
}

// Config lists for Menu layout
const MENU_ALL: MenuEntry[] = [
  { id: "dashboard", category: "MENU UTAMA", label: "Dashboard" },
  { id: "atlet", category: "MENU UTAMA", label: "Atlet" },
  { id: "dojo", category: "MENU UTAMA", label: "Dojo" },
  { id: "pelatih", category: "MENU UTAMA", label: "Pelatih" },
  { id: "pengurus", category: "MENU UTAMA", label: "Pengurus" },
  { id: "jadwalAbsensi", category: "AKTIVITAS", label: "Jadwal & Absensi" },
  { id: "ujianSabuk", category: "AKTIVITAS", label: "Ujian Sabuk" },
  { id: "iuranPembayaran", category: "KEUANGAN", label: "Iuran & Pembayaran" },
  { id: "laporan", category: "LAPORAN", label: "Laporan" },
  { id: "pengaturan", category: "PENGATURAN", label: "Pengaturan" },
  { id: "manajemenUser", category: "PENGATURAN", label: "Manajemen User" },
];
