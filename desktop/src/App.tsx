import { useState } from "react";
import LoginPage from "./pages/LoginPage";
import DashboardPage from "./pages/DashboardPage";
import "./App.css";

function App() {
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [userRole, setUserRole] = useState("Pengurus");
  const [userName, setUserName] = useState("Sensei Kim Hariyono");
  const [userPosition, setUserPosition] = useState("Ketua Bidang Pembinaan Prestasi");

  async function handleLogin(email: string, password: string): Promise<boolean> {
    console.log("Login attempt:", email, password);
    
    const lowerInput = email.toLowerCase().trim();

    // 1. Intelligent mapping for common preset credentials
    if (lowerInput.includes("admin") || lowerInput === "kim" || lowerInput.includes("hariyono")) {
      setUserName("Sensei Kim Hariyono");
      setUserPosition("Ketua Bidang Pembinaan Prestasi");
      setUserRole("Pengurus");
    } else if (lowerInput.includes("bambang")) {
      setUserName("Ir. Bambang Wijaya, M.T.");
      setUserPosition("Ketua Umum Cabang");
      setUserRole("Pengurus");
    } else if (lowerInput.includes("rudi")) {
      setUserName("Rudi Hartono, S.H.");
      setUserPosition("Sekretaris Umum");
      setUserRole("Pengurus");
    } else if (lowerInput.includes("lilis")) {
      setUserName("Lilis Indrawati, S.E.");
      setUserPosition("Bendahara Umum");
      setUserRole("Pengurus");
    } else if (lowerInput.includes("hendra")) {
      setUserName("Sensei Hendra Wijaya");
      setUserPosition("Pelatih Kepala Dojo GOR");
      setUserRole("Pelatih");
    } else if (lowerInput.includes("parent") || lowerInput.includes("orang") || lowerInput.includes("tua") || lowerInput.includes("budi")) {
      setUserName("Budi Santoso");
      setUserPosition("Orang Tua (Wali Atlet)");
      setUserRole("Orang Tua");
    } else {
      // 2. Parse any dynamic name input beautifully
      let cleanName = "";
      if (lowerInput.includes("@")) {
        const part = email.split("@")[0];
        cleanName = part.split(/[\._-]+/).map(word => word.charAt(0).toUpperCase() + word.slice(1)).join(" ");
      } else {
        cleanName = email.split(/[\s\._-]+/).map(word => word.charAt(0).toUpperCase() + word.slice(1)).join(" ");
      }
      
      // Prevent numbers-only or blank names
      if (/^\d+$/.test(cleanName) || !cleanName) {
        cleanName = `User NIA ${email}`;
      }

      setUserName(cleanName);

      // Determine dynamic role & position
      if (lowerInput.includes("pelatih") || lowerInput.includes("coach") || lowerInput.includes("sensei") || lowerInput.includes("senpai")) {
        setUserRole("Pelatih");
        setUserPosition("Pelatih Dojo INKAI");
      } else if (lowerInput.includes("wali") || lowerInput.includes("ortu")) {
        setUserRole("Orang Tua");
        setUserPosition("Wali Orang Tua Atlet");
      } else {
        setUserRole("Pengurus");
        setUserPosition("Pengurus Cabang INKAI");
      }
    }

    setIsLoggedIn(true);
    return true;
  }

  function handleLogout() {
    setIsLoggedIn(false);
  }

  if (isLoggedIn) {
    return (
      <DashboardPage
        onLogout={handleLogout}
        userRole={userRole}
        userName={userName}
        userPosition={userPosition}
      />
    );
  }

  return <LoginPage onLogin={handleLogin} />;
}

export default App;
