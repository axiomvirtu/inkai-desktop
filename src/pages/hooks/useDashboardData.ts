import { useState, useEffect } from "react";
import type {
  AthleteModel,
  DojoModel,
  CoachModel,
  ScheduleModel,
  BeltExamSession,
  PaymentModel,
  NotificationModel,
  SettingModel,
  PengurusModel,
  UserModel,
} from "../types";

import { registerUserInFirebase } from "../../firebase";
import { getSabukColor, getDayName } from "../../utils";
import { BASE_URL } from "../../config";
import { portalRequest } from "../../tauriApi";

export const useDashboardData = () => {
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  const [athletes, setAthletes] = useState<AthleteModel[]>([]);
  const [dojos, setDojos] = useState<DojoModel[]>([]);
  const [coaches, setCoaches] = useState<CoachModel[]>([]);
  const [schedules, setSchedules] = useState<ScheduleModel[]>([]);
  const [sessions, setSessions] = useState<BeltExamSession[]>([]);
  const [payments, setPayments] = useState<PaymentModel[]>([]);
  const [notifications, setNotifications] = useState<NotificationModel[]>([]);
  const [settings, setSettings] = useState<SettingModel[]>([]);
  const [pengurus, setPengurus] = useState<PengurusModel[]>([]);
  const [users, setUsers] = useState<UserModel[]>([]);

  const fetchAllData = async () => {
    setLoading(true);
    setError(null);
    try {
      // Parallelize network requests but still process dependent data in order
      const endpointList = [
        { key: "dojos", req: fetch(`${BASE_URL}/api/dojos`) },
        { key: "athletes", req: fetch(`${BASE_URL}/api/athletes`) },
        { key: "coaches", req: fetch(`${BASE_URL}/api/coaches`) },
        { key: "pengurus", req: fetch(`${BASE_URL}/api/pengurus`) },
        { key: "schedules", req: fetch(`${BASE_URL}/api/schedules`) },
        { key: "exams", req: fetch(`${BASE_URL}/api/belt-exams`) },
        { key: "bills", req: fetch(`${BASE_URL}/api/payments/bills`) },
        { key: "notifications", req: fetch(`${BASE_URL}/api/notifications`) },
      ];
      const usersPromise = portalRequest(`${BASE_URL}/api/users`);

      const settled = await Promise.allSettled([...endpointList.map((e) => e.req), usersPromise]);
      const jsonMap: Record<string, any> = {};
      for (let i = 0; i < endpointList.length; i++) {
        const key = endpointList[i].key;
        const res = settled[i];
        if (res.status === "fulfilled" && res.value.ok) {
          try {
            jsonMap[key] = await res.value.json();
          } catch (e) {
            console.error(`Failed parsing JSON for ${key}`, e);
            jsonMap[key] = null;
          }
        } else {
          console.error(`Failed fetching ${key}`, res.status === "rejected" ? res.reason : `Status ${res.value?.status}`);
          jsonMap[key] = null;
        }
      }

      const usersResult = settled[endpointList.length];
      if (usersResult.status === "fulfilled") {
        jsonMap["users"] = usersResult.value;
      } else {
        console.error("Failed fetching users", usersResult.reason);
        jsonMap["users"] = null;
      }

      // Process dojos first (athletes may depend on it)
      const dojoJson = jsonMap["dojos"] || {};
      const loadedDojos: DojoModel[] = (dojoJson.data || []).map((d: any) => {
        let summaryObj = {
          namaSingkat: d.name,
          alamat: d.address || "",
          telepon: "-",
          email: "-",
          tahunBerdiri: "2026",
          ketua: d.pengurus || "-",
          sekretaris: "-",
          bendahara: "-",
          totalAtlet: 0,
          totalPelatih: 1,
          totalPengurus: 1,
          jadwalAktif: 2,
        };
        if (d.summary_json) {
          try {
            summaryObj = { ...summaryObj, ...JSON.parse(d.summary_json) };
          } catch (e) {
            console.error("Error parsing dojo summary_json", e);
          }
        }
        return {
          id: d.id,
          name: d.name,
          kota: d.branch || "Pasuruan",
          provinsi: d.provinsi || "Jawa Timur",
          pengurus: d.pengurus || "",
          jumlahPelatih: summaryObj.totalPelatih || 1,
          jumlahAtlet: summaryObj.totalAtlet || 0,
          status: d.status || "Aktif",
          imageUrl: d.image_url || "gor",
          lokasiLabel: d.branch || d.address || "Pasuruan",
          summary: summaryObj,
        };
      });
      setDojos(loadedDojos);

      // Athletes (use dojos if available)
      const athleteJson = jsonMap["athletes"] || {};
      const loadedAthletes: AthleteModel[] = (athleteJson.data || []).map((a: any) => {
        let profileObj = {
          tempatTanggalLahir: a.birth_date ? `Pasuruan, ${a.birth_date}` : "Pasuruan",
          jenisKelamin: a.gender || "Laki-laki",
          golonganDarah: "O",
          alamat: "Pasuruan",
          email: a.nisp || "-",
          noHp: "-",
          sekolah: "-",
          ayah: "-",
          ibu: "-",
          emailOrtu: "-",
          kontakDaruratNama: "-",
          kontakDaruratHubungan: "-",
          kontakDaruratHp: "-",
          alergi: "Tidak ada",
          riwayatCedera: "Tidak ada",
        };
        if (a.profile_json) {
          try {
            profileObj = { ...profileObj, ...JSON.parse(a.profile_json) };
          } catch (e) {
            console.error("Error parsing athlete profile_json", e);
          }
        }
        // Resolve Dojo Name
        const dojoName = loadedDojos.find((d) => d.id === a.dojo_id)?.name || a.branch || "Dojo Pusat";
        return {
          id: a.id,
          name: a.name,
          dojo: dojoName,
          sabuk: a.sabuk || "Putih",
          sabukLabel: a.sabuk_label || "Kyu 8",
          sabukColor: a.sabuk_color && typeof a.sabuk_color === "string" ? a.sabuk_color : getSabukColor(a.sabuk || "Putih"),
          pelatih: a.pelatih || "-",
          tglMasuk: a.created_at ? a.created_at.split(" ")[0] : new Date().toISOString().split("T")[0],
          status: a.status || "Aktif",
          avatarUrl: a.avatar_url || (a.name ? a.name.split(" ").map((n: string) => n[0]).join("").slice(0, 2).toUpperCase() : "AT"),
          profile: profileObj,
        };
      });
      setAthletes(loadedAthletes);

      // Coaches
      const coachJson = jsonMap["coaches"] || {};
      const loadedCoaches: CoachModel[] = (coachJson.data || []).map((c: any) => {
        let noHp = "-";
        if (c.profile_json) {
          try {
            const p = JSON.parse(c.profile_json);
            noHp = p.noHp || "-";
          } catch {}
        }
        return {
          id: c.id,
          name: c.name,
          sabuk: c.sabuk_label || c.sabuk || "Hitam",
          dojo: c.dojo_name || "Dojo Pusat",
          noHp,
          status: c.status || "Aktif",
        };
      });
      setCoaches(loadedCoaches);

      // Pengurus
      const pengurusJson = jsonMap["pengurus"] || {};
      const loadedPengurus: PengurusModel[] = (pengurusJson.data || []).map((p: any) => ({
        id: p.id,
        name: p.name,
        role: p.jabatan || "Anggota",
      }));
      setPengurus(loadedPengurus);

      // Schedules
      const scheduleJson = jsonMap["schedules"] || {};
      const loadedSchedules: ScheduleModel[] = (scheduleJson.data || []).map((s: any) => {
        let pelatih = "Senpai Bambang Wijaya";
        let desc = "";
        let checklist: { [key: string]: boolean } = {};
        if (s.attendance) {
          try {
            const att = JSON.parse(s.attendance);
            pelatih = att.pelatih || pelatih;
            desc = att.desc || desc;
            checklist = att.checklist || {};
          } catch {}
        }
        const dateKey = s.date_key || (s.start_datetime ? s.start_datetime.split("T")[0] : new Date().toISOString().split("T")[0]);
        return {
          id: s.id,
          title: s.title,
          dojo: s.location || "Dojo Pusat",
          date: dateKey,
          hari: getDayName(dateKey),
          jam: s.time_label || "15:30 - 17:30",
          pelatih,
          type: s.event_type ? (s.event_type.charAt(0).toUpperCase() + s.event_type.slice(1) as any) : "Latihan",
          desc,
          checklist,
        };
      });
      setSchedules(loadedSchedules);

      // Exams
      const examJson = jsonMap["exams"] || {};
      const loadedExams: BeltExamSession[] = (examJson.data || []).map((e: any) => ({
        id: e.id,
        title: e.title,
        dojo: e.dojo || "Dojo Pusat",
        tanggal: e.tanggal || "",
        waktu: e.waktu || "",
        pelatih: e.pelatih || "",
        status: e.status === "Dijadwalkan" ? "Terjadwal" : (e.status === "Selesai" ? "Selesai" : "Berlangsung"),
        participants: (e.participants || []).map((p: any) => ({
          id: p.id,
          athleteId: p.athlete_id,
          athleteName: p.athlete_name,
          sabukAwal: p.sabuk_awal || "Putih",
          sabukTarget: p.sabuk_target || "Kuning",
          result: p.result === "menunggu" ? "Belum Ujian" : (p.result || "Belum Ujian"),
        })),
      }));
      setSessions(loadedExams);

      // Payments
      const billJson = jsonMap["bills"] || {};
      const loadedPayments: PaymentModel[] = (billJson.data || []).map((p: any) => ({
        id: p.id,
        atletName: p.athlete_name || "",
        dojo: p.dojo || "",
        bulan: p.billing_period_key || p.title || "",
        jumlah: p.amount_label || "",
        status: p.status === "lunas" ? "Lunas" : (p.status === "pending" ? "Pending" : "Belum Bayar"),
        tanggal: p.due_date_label || p.due_date || "-",
      }));
      setPayments(loadedPayments);

      // Users
      try {
        const usersJson = jsonMap["users"] || {};
        if (usersJson && usersJson.data) {
          const loadedUsers: UserModel[] = (usersJson.data || []).map((u: any) => ({
            id: u.id,
            name: u.name,
            email: u.email,
            role: u.role,
            is_active: u.is_active === 1 || u.is_active === true,
            phone: u.phone || "",
            extra: u.extra || "",
          }));
          setUsers(loadedUsers);
        }
      } catch (e) {
        console.error("Failed to process users", e);
      }

      // Notifications
      try {
        const notifJson = jsonMap["notifications"] || {};
        if (notifJson && notifJson.success && Array.isArray(notifJson.data)) {
          const loadedNotifs: NotificationModel[] = notifJson.data.map((n: any) => ({
            id: n.id,
            message: n.headings?.en || n.headings?.id || n.contents?.en || n.contents?.id || "Pemberitahuan Baru",
            read: false,
            timestamp: n.queued_at ? new Date(n.queued_at * 1000).toLocaleDateString("id-ID") : "Baru saja",
          }));
          setNotifications(loadedNotifs);
        }
      } catch (e) {
        console.error("Failed to process notifications", e);
      }

    } catch (err: any) {
      console.error("Gagal mengambil data dari API", err);
      setError("Gagal sinkronisasi data dari server database.");
    } finally {
      setLoading(false);
    }
  };

  // Coach Operations
  const createCoach = async (data: Omit<CoachModel, "id">) => {
    try {
      const res = await fetch(`${BASE_URL}/api/coaches`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: data.name,
          sabuk_label: data.sabuk,
          dojo_name: data.dojo,
          profile_json: JSON.stringify({ noHp: data.noHp }),
          status: data.status,
        }),
      });
      if (res.ok) {
        const json = await res.json();
        const newCoach: CoachModel = { ...data, id: json.id };
        setCoaches(prev => [newCoach, ...prev]);
        return true;
      }
    } catch (e) {
      console.error("Failed to create coach", e);
    }
    return false;
  };

  const updateCoach = async (id: string, data: CoachModel) => {
    try {
      const res = await fetch(`${BASE_URL}/api/coaches/${id}`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: data.name,
          sabuk_label: data.sabuk,
          dojo_name: data.dojo,
          profile_json: JSON.stringify({ noHp: data.noHp }),
          status: data.status,
        }),
      });
      if (res.ok) {
        setCoaches(prev => prev.map(c => c.id === id ? data : c));
        return true;
      }
    } catch (e) {
      console.error("Failed to update coach", e);
    }
    return false;
  };

  const deleteCoach = async (id: string) => {
    try {
      const res = await fetch(`${BASE_URL}/api/coaches/${id}`, {
        method: "DELETE",
      });
      if (res.ok) {
        setCoaches(prev => prev.filter(c => c.id !== id));
        return true;
      }
    } catch (e) {
      console.error("Failed to delete coach", e);
    }
    return false;
  };

  // Pengurus Operations
  const createPengurus = async (data: Omit<PengurusModel, "id">) => {
    try {
      const res = await fetch(`${BASE_URL}/api/pengurus`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: data.name,
          jabatan: data.role,
          status: "Aktif",
        }),
      });
      if (res.ok) {
        const json = await res.json();
        const newP: PengurusModel = { ...data, id: json.id };
        setPengurus(prev => [newP, ...prev]);
        return true;
      }
    } catch (e) {
      console.error("Failed to create pengurus", e);
    }
    return false;
  };

  const updatePengurus = async (id: string, data: PengurusModel) => {
    try {
      const res = await fetch(`${BASE_URL}/api/pengurus/${id}`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: data.name,
          jabatan: data.role,
          status: "Aktif",
        }),
      });
      if (res.ok) {
        setPengurus(prev => prev.map(p => p.id === id ? data : p));
        return true;
      }
    } catch (e) {
      console.error("Failed to update pengurus", e);
    }
    return false;
  };

  const deletePengurus = async (id: string) => {
    try {
      const res = await fetch(`${BASE_URL}/api/pengurus/${id}`, {
        method: "DELETE",
      });
      if (res.ok) {
        setPengurus(prev => prev.filter(p => p.id !== id));
        return true;
      }
    } catch (e) {
      console.error("Failed to delete pengurus", e);
    }
    return false;
  };

  // User Management Operations (X-Portal-Key authenticated)
  const createUser = async (data: any) => {
    try {
      // 1. Register in Firebase Auth first to get the UID
      let firebaseUid = "";
      try {
        firebaseUid = await registerUserInFirebase(data.email, data.name, data.password || "ganti-saya-sandi");
      } catch (err: any) {
        console.error("Failed to register in Firebase Auth:", err);
        alert(err.message || "Gagal membuat akun di Firebase Auth.");
        return false;
      }

      // 2. Save in D1 SQLite using the Firebase UID as the user ID
      await portalRequest(`${BASE_URL}/api/users`, {
        method: "POST",
        body: {
          ...data,
          id: firebaseUid,
        },
      });

      const newUser: UserModel = {
        id: firebaseUid,
        name: data.name,
        email: data.email,
        role: data.role,
        is_active: data.is_active === 1 || data.is_active === true,
        phone: data.phone || "",
        extra: data.extra || "",
      };
      setUsers((prev) => [newUser, ...prev]);
      return true;
    } catch (e) {
      console.error("Failed to create user", e);
    }
    return false;
  };

  const updateUser = async (id: string, data: any) => {
    try {
      await portalRequest(`${BASE_URL}/api/users/${id}`, {
        method: "PUT",
        body: data,
      });
      setUsers((prev) =>
        prev.map((u) =>
          u.id === id
            ? {
                ...u,
                name: data.name !== undefined ? data.name : u.name,
                email: data.email !== undefined ? data.email : u.email,
                role: data.role !== undefined ? data.role : u.role,
                is_active:
                  data.is_active !== undefined
                    ? data.is_active === 1 || data.is_active === true
                    : u.is_active,
                phone: data.phone !== undefined ? data.phone : u.phone,
                extra: data.extra !== undefined ? data.extra : u.extra,
              }
            : u
        )
      );
      return true;
    } catch (e) {
      console.error("Failed to update user", e);
    }
    return false;
  };

  const deleteUser = async (id: string) => {
    try {
      await portalRequest(`${BASE_URL}/api/users/${id}`, {
        method: "DELETE",
      });
      setUsers((prev) => prev.filter((u) => u.id !== id));
      return true;
    } catch (e) {
      console.error("Failed to delete user", e);
    }
    return false;
  };

  useEffect(() => {
    fetchAllData();
  }, []);

  return {
    athletes,
    setAthletes,
    dojos,
    setDojos,
    coaches,
    setCoaches,
    schedules,
    setSchedules,
    sessions,
    setSessions,
    payments,
    setPayments,
    notifications,
    setNotifications,
    settings,
    setSettings,
    pengurus,
    setPengurus,
    users,
    setUsers,
    loading,
    error,
    refetch: fetchAllData,
    createCoach,
    updateCoach,
    deleteCoach,
    createPengurus,
    updatePengurus,
    deletePengurus,
    createUser,
    updateUser,
    deleteUser,
  };
};
