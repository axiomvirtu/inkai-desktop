import React, { useState } from "react";
import { apiUrl } from "../../config";
import { portalUpload } from "../../tauriApi";

interface PengaturanViewProps {
  triggerNotification: (msg: string) => void;
}

export const PengaturanView: React.FC<PengaturanViewProps> = ({ triggerNotification }) => {
  const [apkFile, setApkFile] = useState<File | null>(null);
  const [exeFile, setExeFile] = useState<File | null>(null);
  const [apkProgress, setApkProgress] = useState<number>(0);
  const [exeProgress, setExeProgress] = useState<number>(0);
  const [versionProgress, setVersionProgress] = useState<number>(0);
  
  const [isPublishing, setIsPublishing] = useState(false);
  const [publishStep, setPublishStep] = useState<string>("");

  const [releaseVersion, setReleaseVersion] = useState("1.0.1");
  const [releaseChangelog, setReleaseChangelog] = useState("Peningkatan stabilitas dan perbaikan bug.");

  const BASE_URL = apiUrl("");
  const apkDownloadUrl = `${BASE_URL}/api/uploads/latest.apk`;
  const exeDownloadUrl = `${BASE_URL}/api/uploads/latest.exe`;

  const copyToClipboard = (text: string, type: string) => {
    navigator.clipboard.writeText(text);
    triggerNotification(`Link unduh ${type} berhasil disalin ke clipboard!`);
  };

  const doUploadFile = async (file: File, key: string, setProgress: (p: number) => void): Promise<boolean> => {
    setProgress(10);
    const formData = new FormData();
    formData.append("file", file);
    formData.append("key", key);

    try {
      setProgress(40);
      await portalUpload<any>(`${BASE_URL}/api/upload`, file, "file", { key });
      setProgress(80);
      setProgress(100);
      return true;
    } catch (e: any) {
      triggerNotification(`Gagal mengunggah ${key}: ${e.message}`);
      return false;
    }
  };

  const handlePublishUpdate = async () => {
    if (!releaseVersion.trim() || !releaseChangelog.trim()) {
      triggerNotification("Nomor versi rilis dan catatan rilis wajib diisi!");
      return;
    }
    
    if (!apkFile && !exeFile) {
      triggerNotification("Anda harus melampirkan minimal satu file installer (.apk atau .exe) untuk dipublikasikan.");
      return;
    }

    setIsPublishing(true);
    
    // 1. Upload APK if present
    if (apkFile) {
      setPublishStep("Mengunggah Aplikasi Android (.apk)...");
      const success = await doUploadFile(apkFile, "latest.apk", setApkProgress);
      if (!success) {
        setIsPublishing(false);
        return;
      }
    }

    // 2. Upload EXE if present
    if (exeFile) {
      setPublishStep("Mengunggah Aplikasi Windows (.exe)...");
      const success = await doUploadFile(exeFile, "latest.exe", setExeProgress);
      if (!success) {
        setIsPublishing(false);
        return;
      }
    }

    // 3. Generate and Upload version.json
    setPublishStep("Menerbitkan Metadata Pembaruan (version.json)...");
    const versionData = {
      latest_version: releaseVersion.trim(),
      changelog: releaseChangelog.split("\n").filter(line => line.trim() !== ""),
      apk_url: apkDownloadUrl,
      exe_url: exeDownloadUrl,
      published_at: new Date().toISOString()
    };
    
    const versionBlob = new Blob([JSON.stringify(versionData, null, 2)], { type: "application/json" });
    const versionFile = new File([versionBlob], "version.json", { type: "application/json" });
    
    const versionSuccess = await doUploadFile(versionFile, "version.json", setVersionProgress);
    
    if (versionSuccess) {
      triggerNotification(`Pembaruan Versi ${releaseVersion} berhasil dipublikasikan! Seluruh perangkat akan segera mendapatkan pembaruan.`);
      // Reset form on success
      setApkFile(null);
      setExeFile(null);
      setApkProgress(0);
      setExeProgress(0);
      setVersionProgress(0);
    }
    
    setIsPublishing(false);
    setPublishStep("");
  };

  return (
    <div className="dp-feature-view" style={{ animation: "fadeIn 0.3s ease-out" }}>
      <div className="dp-view-header" style={{ marginBottom: "24px" }}>
        <div>
          <h1 className="dp-view-title" style={{ fontSize: "24px", fontWeight: "800", color: "#2D3436", margin: "0 0 4px 0" }}>
            Sistem Pembaruan & Distribusi Aplikasi
          </h1>
          <p className="dp-view-subtitle" style={{ fontSize: "13px", color: "#636E72", margin: 0 }}>
            Pengaturan › Manajemen Rilis (Over-The-Air Update)
          </p>
        </div>
      </div>

      <div style={{
        backgroundColor: "#fff",
        borderRadius: "16px",
        border: "1px solid #E5E7EB",
        boxShadow: "0 4px 20px rgba(0,0,0,0.03)",
        padding: "24px",
        marginBottom: "24px"
      }}>
        <h3 style={{ margin: "0 0 16px 0", fontSize: "16px", fontWeight: "700", color: "#2D3436" }}>Metadata Rilis Pembaruan</h3>
        <p style={{ fontSize: "13px", color: "#636E72", lineHeight: "1.6", margin: "0 0 20px 0" }}>
          Tentukan nomor versi untuk rilis terbaru ini dan sampaikan perubahan apa saja yang telah dilakukan.
          Aplikasi di seluruh perangkat (Mobile & Desktop) akan otomatis mengecek versi ini saat diakses.
        </p>

        <div style={{ display: "grid", gridTemplateColumns: "1fr 2fr", gap: "20px" }}>
          <div>
            <label style={{ display: "block", fontSize: "13px", fontWeight: "600", color: "#4B5563", marginBottom: "8px" }}>Nomor Versi Rilis *</label>
            <input 
              type="text" 
              value={releaseVersion}
              onChange={(e) => setReleaseVersion(e.target.value)}
              placeholder="Contoh: 1.0.2"
              style={{
                width: "100%", padding: "10px 12px", border: "1px solid #D1D5DB", borderRadius: "8px", 
                fontSize: "14px", color: "#1F2937", outline: "none"
              }}
            />
          </div>
          <div>
            <label style={{ display: "block", fontSize: "13px", fontWeight: "600", color: "#4B5563", marginBottom: "8px" }}>Catatan Rilis (Changelog) *</label>
            <textarea 
              value={releaseChangelog}
              onChange={(e) => setReleaseChangelog(e.target.value)}
              placeholder="Baris per baris penjelasan fitur baru..."
              rows={3}
              style={{
                width: "100%", padding: "10px 12px", border: "1px solid #D1D5DB", borderRadius: "8px", 
                fontSize: "14px", color: "#1F2937", outline: "none", resize: "vertical"
              }}
            />
          </div>
        </div>
      </div>

      <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(360px, 1fr))", gap: "24px", marginBottom: "32px" }}>
        
        {/* Android APK Upload Card */}
        <div style={{
          backgroundColor: "#fff",
          borderRadius: "16px",
          border: "1px solid #E5E7EB",
          padding: "24px",
          display: "flex",
          flexDirection: "column",
          position: "relative"
        }}>
          <div style={{ display: "flex", alignItems: "center", marginBottom: "16px" }}>
            <div style={{
              backgroundColor: "#E6F4EA",
              borderRadius: "12px",
              width: "48px",
              height: "48px",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              marginRight: "16px",
              fontSize: "24px"
            }}>🤖</div>
            <div>
              <h3 style={{ margin: 0, fontSize: "16px", fontWeight: "700", color: "#2D3436" }}>File Android (APK)</h3>
              <p style={{ margin: 0, fontSize: "12px", color: "#636E72" }}>Installer Mobile Anggota & Pelatih</p>
            </div>
          </div>

          <div style={{
            border: "2px dashed #D1D5DB",
            borderRadius: "12px",
            padding: "24px 16px",
            textAlign: "center",
            backgroundColor: "#FAFAFA",
            cursor: "pointer",
            position: "relative",
            marginBottom: "20px"
          }}
          onDragOver={(e) => e.preventDefault()}
          onDrop={(e) => {
            e.preventDefault();
            if (e.dataTransfer.files && e.dataTransfer.files[0] && e.dataTransfer.files[0].name.endsWith(".apk")) {
              setApkFile(e.dataTransfer.files[0]);
            }
          }}>
            <input
              type="file"
              accept=".apk"
              onChange={(e) => {
                if (e.target.files && e.target.files[0]) setApkFile(e.target.files[0]);
              }}
              style={{ position: "absolute", top: 0, left: 0, width: "100%", height: "100%", opacity: 0, cursor: "pointer" }}
            />
            <div style={{ fontSize: "28px", marginBottom: "8px" }}>📦</div>
            <div style={{ fontSize: "13px", fontWeight: "600", color: "#4B5563" }}>
              {apkFile ? apkFile.name : "Pilih file .apk atau seret ke sini"}
            </div>
          </div>

          {isPublishing && apkProgress > 0 && (
            <div style={{ marginBottom: "20px" }}>
              <div style={{ height: "6px", backgroundColor: "#E5E7EB", borderRadius: "3px", overflow: "hidden" }}>
                <div style={{ height: "100%", width: `${apkProgress}%`, backgroundColor: "#10B981", transition: "width 0.2s" }} />
              </div>
            </div>
          )}

          <div style={{
            backgroundColor: "#F3F4F6", borderRadius: "8px", padding: "12px",
            display: "flex", alignItems: "center", justifyContent: "space-between", fontSize: "12px", marginTop: "auto"
          }}>
            <span style={{ color: "#4B5563", textOverflow: "ellipsis", overflow: "hidden", whiteSpace: "nowrap", maxWidth: "200px" }}>
              Link Statis: {apkDownloadUrl}
            </span>
            <button onClick={() => copyToClipboard(apkDownloadUrl, "APK")} style={{ background: "none", border: "none", color: "#9B1B1B", fontWeight: "600", cursor: "pointer" }}>Salin Link</button>
          </div>
        </div>

        {/* Windows EXE Upload Card */}
        <div style={{
          backgroundColor: "#fff",
          borderRadius: "16px",
          border: "1px solid #E5E7EB",
          padding: "24px",
          display: "flex",
          flexDirection: "column",
          position: "relative"
        }}>
          <div style={{ display: "flex", alignItems: "center", marginBottom: "16px" }}>
            <div style={{
              backgroundColor: "#E8F0FE",
              borderRadius: "12px",
              width: "48px",
              height: "48px",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              marginRight: "16px",
              fontSize: "24px"
            }}>💻</div>
            <div>
              <h3 style={{ margin: 0, fontSize: "16px", fontWeight: "700", color: "#2D3436" }}>File Windows (EXE)</h3>
              <p style={{ margin: 0, fontSize: "12px", color: "#636E72" }}>Installer Desktop Admin & Pengurus</p>
            </div>
          </div>

          <div style={{
            border: "2px dashed #D1D5DB",
            borderRadius: "12px",
            padding: "24px 16px",
            textAlign: "center",
            backgroundColor: "#FAFAFA",
            cursor: "pointer",
            position: "relative",
            marginBottom: "20px"
          }}
          onDragOver={(e) => e.preventDefault()}
          onDrop={(e) => {
            e.preventDefault();
            if (e.dataTransfer.files && e.dataTransfer.files[0] && e.dataTransfer.files[0].name.endsWith(".exe")) {
              setExeFile(e.dataTransfer.files[0]);
            }
          }}>
            <input
              type="file"
              accept=".exe"
              onChange={(e) => {
                if (e.target.files && e.target.files[0]) setExeFile(e.target.files[0]);
              }}
              style={{ position: "absolute", top: 0, left: 0, width: "100%", height: "100%", opacity: 0, cursor: "pointer" }}
            />
            <div style={{ fontSize: "28px", marginBottom: "8px" }}>📦</div>
            <div style={{ fontSize: "13px", fontWeight: "600", color: "#4B5563" }}>
              {exeFile ? exeFile.name : "Pilih file .exe atau seret ke sini"}
            </div>
          </div>

          {isPublishing && exeProgress > 0 && (
            <div style={{ marginBottom: "20px" }}>
              <div style={{ height: "6px", backgroundColor: "#E5E7EB", borderRadius: "3px", overflow: "hidden" }}>
                <div style={{ height: "100%", width: `${exeProgress}%`, backgroundColor: "#3B82F6", transition: "width 0.2s" }} />
              </div>
            </div>
          )}

          <div style={{
            backgroundColor: "#F3F4F6", borderRadius: "8px", padding: "12px",
            display: "flex", alignItems: "center", justifyContent: "space-between", fontSize: "12px", marginTop: "auto"
          }}>
            <span style={{ color: "#4B5563", textOverflow: "ellipsis", overflow: "hidden", whiteSpace: "nowrap", maxWidth: "200px" }}>
              Link Statis: {exeDownloadUrl}
            </span>
            <button onClick={() => copyToClipboard(exeDownloadUrl, "EXE")} style={{ background: "none", border: "none", color: "#9B1B1B", fontWeight: "600", cursor: "pointer" }}>Salin Link</button>
          </div>
        </div>
      </div>

      {/* Publish Action Button */}
      <div style={{
        backgroundColor: "#fff",
        borderRadius: "16px",
        border: "1px solid #FCA5A5",
        boxShadow: "0 10px 25px rgba(155, 27, 27, 0.05)",
        padding: "24px",
        display: "flex",
        flexDirection: "column",
        alignItems: "center"
      }}>
        {isPublishing && (
          <p style={{ margin: "0 0 16px 0", fontSize: "14px", fontWeight: "600", color: "#9B1B1B", animation: "pulse 1.5s infinite" }}>
            ⏳ {publishStep}
          </p>
        )}
        <button
          onClick={handlePublishUpdate}
          disabled={isPublishing || (!apkFile && !exeFile)}
          style={{
            padding: "16px 40px",
            backgroundColor: (!apkFile && !exeFile) ? "#E5E7EB" : "#9B1B1B",
            color: (!apkFile && !exeFile) ? "#9CA3AF" : "#fff",
            border: "none",
            borderRadius: "12px",
            fontSize: "16px",
            fontWeight: "700",
            cursor: isPublishing || (!apkFile && !exeFile) ? "not-allowed" : "pointer",
            transition: "all 0.2s ease",
            boxShadow: (!apkFile && !exeFile) ? "none" : "0 4px 12px rgba(155, 27, 27, 0.3)"
          }}
        >
          🚀 Terbitkan Pembaruan Ke Seluruh Perangkat
        </button>
        <p style={{ fontSize: "12px", color: "#9CA3AF", marginTop: "12px", textAlign: "center" }}>
          Pastikan file yang diunggah sudah benar. Sekali diterbitkan, aplikasi di lapangan akan otomatis mendapatkan notifikasi.
        </p>
      </div>
      
    </div>
  );
};

export default PengaturanView;
