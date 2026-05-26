import React from "react";
import { NavLink } from "react-router-dom";
import SidebarIcon from "./SidebarIcon";
import logoImage from "../../assets/Logo.png";

interface MenuEntry {
  id: string;
  category: string;
  label: string;
}

interface SidebarProps {
  activeMenu: string;
  setActiveMenu: (menu: string) => void;
  isCollapsed: boolean;
  onLogout: () => void;
  activeRole: string;
  pendingCount: number;
}

const MENU_ALL: MenuEntry[] = [
  { id: "dashboard", category: "MENU UTAMA", label: "Dashboard" },
  { id: "atlet", category: "MENU UTAMA", label: "Atlet" },
  { id: "dojo", category: "MENU UTAMA", label: "Dojo" },
  { id: "pelatih", category: "MENU UTAMA", label: "Pelatih" },
  { id: "pengurus", category: "MENU UTAMA", label: "Pengurus" },
  { id: "jadwalAbsensi", category: "AKTIVITAS", label: "Jadwal & Absensi" },
  { id: "ujianSabuk", category: "AKTIVITAS", label: "Ujian Sabuk" },
  { id: "iuranPembayaran", category: "KEUANGAN", label: "Iuran & Pembayaran" },
  { id: "notifikasi", category: "KOMUNIKASI", label: "Pusat Notifikasi" },
  { id: "laporan", category: "LAPORAN", label: "Laporan" },
  { id: "pengaturan", category: "PENGATURAN", label: "Pengaturan" },
  { id: "manajemenUser", category: "PENGATURAN", label: "Manajemen User" },
];

const getFilteredMenu = (role: string): MenuEntry[] => {
  const r = role.toLowerCase();
  if (r === "admin") {
    return MENU_ALL;
  }
  if (r === "pelatih") {
    return MENU_ALL.filter(item => ["dashboard", "atlet", "dojo", "jadwalAbsensi", "ujianSabuk"].includes(item.id));
  }
  if (r === "orang tua" || r === "orangtua" || r === "orang_tua" || r === "wali") {
    return MENU_ALL.filter(item => ["dashboard", "jadwalAbsensi", "ujianSabuk", "iuranPembayaran"].includes(item.id));
  }
  // Default: Pengurus
  return MENU_ALL.filter(item => !["pengaturan", "manajemenUser"].includes(item.id));
};

export const DashboardSidebar: React.FC<SidebarProps> = ({
  activeMenu,
  setActiveMenu,
  isCollapsed,
  onLogout,
  activeRole,
}) => {
  const filteredMenu = getFilteredMenu(activeRole);
  const categories = Array.from(new Set(filteredMenu.map((item) => item.category)));

  return (
    <aside className={`dp-sidebar ${isCollapsed ? "collapsed" : ""}`}>
      {/* Brand Header */}
      <div className="dp-sidebar-brand">
        <div className="dp-brand-logo">
          <img src={logoImage} alt="INKAI Logo" className="dp-logo-element" />
        </div>
        {!isCollapsed && (
          <div className="dp-brand-text">
            <span className="dp-brand-title">INKAI KABUPATEN</span>
            <span className="dp-brand-subtitle">PASURUAN</span>
          </div>
        )}
      </div>

      {/* Grouped Sidebar Navigation */}
      <nav className="dp-sidebar-nav">
        {categories.map((cat) => (
          <div key={cat} className="dp-nav-category-group">
            {!isCollapsed && <span className="dp-nav-category-title">{cat}</span>}
            <ul className="dp-nav-list" style={{ listStyle: "none", margin: 0, padding: 0 }}>
              {filteredMenu.filter((item) => item.category === cat).map((item) => (
                <li key={item.id}>
                  <NavLink
                    to={`/${item.id}`}
                    className={({ isActive }) => `dp-nav-btn ${isActive ? "active" : ""}`}
                    onClick={() => setActiveMenu(item.id)}
                  >
                    <span className="dp-nav-icon">
                      <SidebarIcon name={item.id} />
                    </span>
                    {!isCollapsed && <span className="dp-nav-label">{item.label}</span>}
                  </NavLink>
                </li>
              ))}
            </ul>
          </div>
        ))}
      </nav>

      {/* Footer area with Logout action */}
      <div className="dp-sidebar-footer">
        <button className="dp-logout-btn" onClick={onLogout}>
          <div className="dp-nav-icon">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
              <polyline points="16 17 21 12 16 7" />
              <line x1="21" y1="12" x2="9" y2="12" />
            </svg>
          </div>
          {!isCollapsed && <span className="dp-nav-label">Keluar Sistem</span>}
        </button>
      </div>
    </aside>
  );
};

export default DashboardSidebar;
