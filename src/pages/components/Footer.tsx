import React from 'react';

const Footer: React.FC = () => {
  return (
    <div className="dp-footer">
      <p>&copy; {new Date().getFullYear()} INKAI Kabupaten Pasuruan. All rights reserved.</p>
    </div>
  );
};

export default Footer;