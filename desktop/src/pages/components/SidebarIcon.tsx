import React from "react";
import Icon from "./Icon";

interface SidebarIconProps {
  name: string;
}

export const SidebarIcon: React.FC<SidebarIconProps> = ({ name }) => {
  return <Icon name={name} size={18} />;
};

export default SidebarIcon;
