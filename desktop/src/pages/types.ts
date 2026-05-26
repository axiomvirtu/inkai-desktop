export interface AthleteProfileDetail {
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

export interface AthleteModel {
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

export interface DojoSummaryDetail {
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

export interface DojoModel {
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

export interface CoachModel {
  id: string;
  name: string;
  sabuk: string;
  dojo: string;
  noHp: string;
  status: string;
}

export interface ScheduleModel {
  id: string;
  title: string;
  dojo: string;
  date: string; // YYYY-MM-DD
  hari: string;
  jam: string;
  pelatih: string;
  type: "Latihan" | "Ujian" | "Kejuaraan";
  desc?: string;
  checklist?: { [key: string]: boolean };
}

export interface BeltExamParticipant {
  athleteId: string;
  athleteName: string;
  sabukAwal: string;
  sabukTarget: string;
  result: "Lulus" | "Kenaikan 2 Tingkat" | "Mengulang" | "Belum Ujian";
}

export interface BeltExamSession {
  id: string;
  title: string;
  dojo: string;
  tanggal: string; // YYYY-MM-DD
  waktu: string;
  pelatih: string;
  status: "Selesai" | "Terjadwal" | "Berlangsung";
  participants: BeltExamParticipant[];
}

export interface PaymentModel {
  id: string;
  atletName: string;
  dojo: string;
  bulan: string;
  jumlah: string;
  status: string;
  tanggal: string;
}

export interface NotificationModel {
  id: string;
  message: string;
  read: boolean;
  timestamp: string;
}

export interface SettingModel {
  key: string;
  value: string;
}

export interface PengurusModel {
  id: string;
  name: string;
  role: string;
}

export interface UserModel {
  id: string;
  name: string;
  email: string;
  role: string;
  is_active?: boolean;
  phone?: string;
  extra?: string;
}
