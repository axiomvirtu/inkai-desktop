import React from "react";
import type {
  AthleteModel,
  DojoModel,
  CoachModel,
  ScheduleModel,
  BeltExamSession,
  PaymentModel,
  NotificationModel,
  PengurusModel,
  UserModel,
} from "../types";
import DashboardView from "./DashboardView";
import AtletView from "./AtletView";
import DojoView from "./DojoView";
import PelatihView from "./PelatihView";
import PengurusView from "./PengurusView";
import UserManagementView from "./UserManagementView";
import JadwalView from "./JadwalView";
import UjianView from "./UjianView";
import IuranView from "./IuranView";
import LaporanView from "./LaporanView";
import PlaceholderView from "./PlaceholderView";
import PengaturanView from "./PengaturanView";
import NotifikasiView from "./NotifikasiView";

interface MainContentProps {
  activeMenu: string;
  userRole?: string;
  userName: string;
  userPosition: string;
  currentDate: string;
  athletes: AthleteModel[];
  dojos: DojoModel[];
  coaches: CoachModel[];
  schedules: ScheduleModel[];
  sessions: BeltExamSession[];
  payments: PaymentModel[];
  notifications: NotificationModel[];
  pengurus: PengurusModel[];
  users: UserModel[];
  setActiveMenu: (menu: string) => void;
  openAthleteAdd: () => void;
  openAthleteEdit: (athlete: AthleteModel) => void;
  deleteAthlete: (id: string) => void;
  openDojoAdd: () => void;
  openDojoEdit: (dojo: DojoModel) => void;
  deleteDojo: (id: string) => void;
  openScheduleEdit: (schedule: ScheduleModel) => void;
  deleteSchedule: (id: string) => void;
  openAbsensi: (sch: ScheduleModel, e: React.MouseEvent) => void;
  updateExamResult: (sessionId: string, athleteId: string, result: any) => void;
  verifyPayment: (id: string) => void;
  triggerNotification: (msg: string) => void;

  // Pelatih (Coach) CRUD
  openCoachAdd: () => void;
  openCoachEdit: (coach: CoachModel) => void;
  deleteCoach: (id: string) => void;

  // Pengurus (Committee) CRUD
  openPengurusAdd: () => void;
  openPengurusEdit: (member: PengurusModel) => void;
  deletePengurus: (id: string) => void;

  // User CRUD
  createUser: (data: any) => Promise<boolean>;
  updateUser: (id: string, data: any) => Promise<boolean>;
  deleteUser: (id: string) => Promise<boolean>;
}

export const DashboardMainContent: React.FC<MainContentProps> = ({
  activeMenu,
  userRole = "admin",
  userName,
  userPosition,
  currentDate,
  athletes,
  dojos,
  coaches,
  schedules,
  sessions,
  payments,
  notifications,
  pengurus,
  users,
  setActiveMenu,
  openAthleteAdd,
  openAthleteEdit,
  deleteAthlete,
  openDojoAdd,
  openDojoEdit,
  deleteDojo,
  openScheduleEdit,
  deleteSchedule,
  openAbsensi,
  updateExamResult,
  verifyPayment,
  triggerNotification,
  openCoachAdd,
  openCoachEdit,
  deleteCoach,
  openPengurusAdd,
  openPengurusEdit,
  deletePengurus,
  createUser,
  updateUser,
  deleteUser,
}) => {
  const renderContent = () => {
    switch (activeMenu) {
      case "dashboard":
        return (
          <DashboardView
            userName={userName}
            userPosition={userPosition}
            currentDate={currentDate}
            athletes={athletes}
            dojos={dojos}
            coaches={coaches}
            schedules={schedules}
            payments={payments}
            notifications={notifications}
            pengurusCount={pengurus.length}
            setActiveMenu={setActiveMenu}
            openAthleteAdd={openAthleteAdd}
            openDojoAdd={openDojoAdd}
            triggerNotification={triggerNotification}
            openAbsensi={openAbsensi}
          />
        );
      case "atlet":
        return (
          <AtletView
            athletes={athletes}
            dojos={dojos}
            onAdd={openAthleteAdd}
            onEdit={openAthleteEdit}
            onDelete={deleteAthlete}
            triggerNotification={triggerNotification}
          />
        );
      case "dojo":
        return (
          <DojoView
            dojos={dojos}
            onAdd={openDojoAdd}
            onEdit={openDojoEdit}
            onDelete={deleteDojo}
          />
        );
      case "pelatih":
        return (
          <PelatihView
            coaches={coaches}
            dojos={dojos}
            onAdd={openCoachAdd}
            onEdit={openCoachEdit}
            onDelete={deleteCoach}
          />
        );
      case "pengurus":
        return (
          <PengurusView
            pengurus={pengurus}
            onAdd={openPengurusAdd}
            onEdit={openPengurusEdit}
            onDelete={deletePengurus}
          />
        );
      case "manajemenUser":
        return (
          <UserManagementView
            users={users}
            onCreate={createUser}
            onUpdate={updateUser}
            onDelete={deleteUser}
            triggerNotification={triggerNotification}
          />
        );
      case "jadwalAbsensi":
        return (
          <JadwalView
            schedules={schedules}
            onEdit={openScheduleEdit}
            onDelete={deleteSchedule}
            openAbsensi={openAbsensi}
          />
        );
      case "ujianSabuk":
        return (
          <UjianView
            sessions={sessions}
            athletes={athletes}
            onUpdateResult={updateExamResult}
          />
        );
      case "iuranPembayaran":
        return (
          <IuranView
            payments={payments}
            onVerify={verifyPayment}
            triggerNotification={triggerNotification}
          />
        );
      case "laporan":
        return <LaporanView triggerNotification={triggerNotification} />;
      case "notifikasi":
        return (
          <NotifikasiView
            dojos={dojos}
            notifications={notifications}
            triggerNotification={triggerNotification}
            userRole={userRole}
          />
        );
      case "pengaturan":
        return <PengaturanView triggerNotification={triggerNotification} />;
      default:
        return (
          <div style={{ padding: "20px" }}>
            Halaman <strong>{activeMenu}</strong> belum diimplementasikan atau tidak sesuai peran Anda.
          </div>
        );
    }
  };

  return <main className="dp-content-area">{renderContent()}</main>;
};

export default DashboardMainContent;
