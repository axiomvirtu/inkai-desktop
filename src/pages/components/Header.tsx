import React from 'react';

interface HeaderProps {
  userName: string;
  userRole: string;
  userPosition: string;
  activeRole: string;
  onActiveRoleChange: (role: string) => void;
  onToggleSidebar: () => void;
  triggerNotification: (msg: string) => void;
}

const Header: React.FC<HeaderProps> = ({
  userName,
  userRole,
  userPosition,
  activeRole,
  onActiveRoleChange,
  onToggleSidebar,
  triggerNotification,
}) => {
  return (
    <div className="dp-header">
      <button onClick={onToggleSidebar} className="dp-sidebar-toggle-btn">☰</button>
      <div className="dp-header-info">
        <span className="dp-header-greeting">Halo, {userName}!</span>
        <span className="dp-header-role">{userPosition} ({activeRole})</span>
      </div>
      {/* Anda bisa menambahkan elemen header lain di sini, seperti notifikasi atau menu pengguna */}
    </div>
  );
};

export default Header;