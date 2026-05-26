import { useState, useEffect } from "react";
import { signInWithEmailAndPassword, signOut, onAuthStateChanged, sendPasswordResetEmail } from "firebase/auth";
import { auth } from "./firebase";
import { apiUrl } from "./config";
import { portalRequest } from "./tauriApi";
import LoginPage from "./pages/LoginPage";
import DashboardPage from "./pages/DashboardPage";
import SetupAdminPage from "./pages/SetupAdminPage";
import RegisterPage from "./pages/RegisterPage";
import "./App.css";

function App() {
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [showSetup, setShowSetup] = useState(false);
  const [showRegister, setShowRegister] = useState(false);
  const [userRole, setUserRole] = useState("Pengurus");
  const [userName, setUserName] = useState("Sensei Kim Hariyono");
  const [userPosition, setUserPosition] = useState("Ketua Bidang Pembinaan Prestasi");
  const [authError, setAuthError] = useState<string | null>(null);

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, async (user) => {
      if (user && user.email) {
        if (sessionStorage.getItem("is_registering") === "true") {
          const displayName = user.displayName || user.email.split("@")[0];
          setUserName(displayName);
          setUserPosition("Administrator");
          setUserRole("admin");
          setAuthError(null);
          setIsLoggedIn(true);
          setShowSetup(false);
          return;
        }

        try {
          const json = await portalRequest<{ success: boolean; data: any[] }>(apiUrl("/api/users"));
          if (json && json.success) {
            const matched = (json.data || []).find(
              (u: any) => u.email?.toLowerCase() === user.email?.toLowerCase()
            );
            if (!matched) {
              console.error("User not found in D1 SQLite Database");
              setAuthError("Akun Anda tidak terdaftar di database lokal. Akses ditolak.");
              setIsLoggedIn(false);
              await signOut(auth);
              return;
            }
            if (!matched.is_active) {
              console.error("User is inactive in D1 SQLite Database");
              setAuthError("Akun Anda dinonaktifkan. Akses ditolak.");
              setIsLoggedIn(false);
              await signOut(auth);
              return;
            }
            // Set properties from matching local DB user
            setUserName(matched.name);
            setUserRole(matched.role);
            setUserPosition(matched.role === "admin" ? "Administrator" : "Pengurus");
            setAuthError(null);
            setIsLoggedIn(true);
            setShowSetup(false);
            return;
          }
        } catch (e) {
          console.error("Failed to verify user status in D1:", e);
        }

        // Fallback for bootstrap / first setup or network issues
        const displayName = user.displayName || user.email.split("@")[0];
        setUserName(displayName);
        setUserPosition("Administrator");
        setUserRole("admin");
        setAuthError(null);
        setIsLoggedIn(true);
        setShowSetup(false);
      } else {
        setIsLoggedIn(false);
      }
    });
    return () => unsubscribe();
  }, []);

  async function handleLogin(email: string, password: string): Promise<boolean> {
    setAuthError(null);
    try {
      await signInWithEmailAndPassword(auth, email, password);
      return true;
    } catch (error) {
      console.error("Firebase login error:", error);
      return false;
    }
  }

  async function handleForgotPassword(email: string) {
    await sendPasswordResetEmail(auth, email);
  }

  async function handleLogout() {
    await signOut(auth);
  }

  function handleSetupSuccess() {
    setShowSetup(false);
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

  if (showSetup) {
    return <SetupAdminPage onSuccess={handleSetupSuccess} onBack={() => setShowSetup(false)} />;
  }

  if (showRegister) {
    return <RegisterPage onBack={() => setShowRegister(false)} />;
  }

  return (
    <LoginPage
      onLogin={handleLogin}
      onForgotPassword={handleForgotPassword}
      onSetupAdmin={() => setShowSetup(true)}
      onRegister={() => setShowRegister(true)}
      authError={authError}
    />
  );
}

export default App;

