import { initializeApp } from "firebase/app";
import { getAuth } from "firebase/auth";

const firebaseConfig = {
  apiKey: import.meta.env.VITE_FIREBASE_API_KEY,
  authDomain: import.meta.env.VITE_FIREBASE_AUTH_DOMAIN,
  databaseURL: import.meta.env.VITE_FIREBASE_DATABASE_URL,
  projectId: import.meta.env.VITE_FIREBASE_PROJECT_ID,
  storageBucket: import.meta.env.VITE_FIREBASE_STORAGE_BUCKET,
  messagingSenderId: import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID,
  appId: import.meta.env.VITE_FIREBASE_APP_ID,
  measurementId: import.meta.env.VITE_FIREBASE_MEASUREMENT_ID
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);

// Initialize Firebase Authentication
export const auth = getAuth(app);

/**
 * Register a user in Firebase Auth using the Identity Toolkit REST API.
 * This avoids signing out the currently logged-in Admin session.
 */
export async function registerUserInFirebase(email: string, name: string, password: string): Promise<string> {
  const apiKey = firebaseConfig.apiKey;
  const signUpRes = await fetch(`https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=${apiKey}`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      email,
      password,
      returnSecureToken: true
    })
  });

  if (!signUpRes.ok) {
    const errorJson = await signUpRes.json();
    const errorMsg = errorJson.error?.message || "Gagal mendaftarkan user di Firebase";
    if (errorMsg === "EMAIL_EXISTS") {
      throw new Error("Email sudah terdaftar di Firebase.");
    }
    throw new Error(errorMsg);
  }

  const signUpJson = await signUpRes.json();
  const firebaseUid = signUpJson.localId;
  const idToken = signUpJson.idToken;

  // Update display name (displayName)
  await fetch(`https://identitytoolkit.googleapis.com/v1/accounts:update?key=${apiKey}`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      idToken,
      displayName: name,
      returnSecureToken: true
    })
  });

  return firebaseUid;
}
