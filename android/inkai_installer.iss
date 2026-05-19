; =====================================================================
; INNO SETUP SCRIPT FOR INKAI KARATE MANAGEMENT SYSTEM
; =====================================================================
; Aplikasi: INKAI Kabupaten Pasuruan
; Dibuat untuk: Kompilasi Executable Desktop (Windows)
; Output Build Source: build\windows\x64\runner\Release\*
; =====================================================================

#define MyAppName "INKAI Karate Management"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "INKAI Kabupaten Pasuruan"
#define MyAppExeName "inkai.exe"
#define MyAppAssocName "INKAI Karate Project"
#define MyAppAssocExt ".inkai"
#define MyAppAssocKey StringChange(MyAppName, " ", "") + MyAppAssocExt

[Setup]
; Informasi Aplikasi dasar
AppId={{6B388053-6E03-4A94-A0C2-8D50E73A870F}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
ChangesAssociations=yes
DisableProgramGroupPage=yes

; Lisensi & Tampilan Wizard Premium
; (Uncomment baris di bawah ini jika Anda ingin menyertakan dokumen lisensi kustom)
; LicenseFile=LICENSE.txt

; Pengaturan Tampilan & File Output
OutputDir=installer_output
OutputBaseFilename=INKAI_Pasuruan_Setup_x64
Compression=lzma
SolidCompression=yes
WizardStyle=modern

; Tentukan target instalasi 64-bit
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; Salin file eksekutabel utama dari build Windows Release Flutter
Source: "build\windows\x64\runner\Debug\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion

; Salin semua file library (.dll) dan folder pendukung (data, assets, dll.) secara rekursif
Source: "build\windows\x64\runner\Debug\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Excludes: "{#MyAppExeName}"

[Registry]
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocExt}"; ValueType: string; ValueName: ""; ValueData: "{#MyAppAssocKey}"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocKey}"; ValueType: string; ValueName: ""; ValueData: "{#MyAppAssocName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocKey}\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#MyAppExeName},0"
Root: HKA; Subkey: "Software\Classes\{#MyAppAssocKey}\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"""
Root: HKA; Subkey: "Software\CurrentVersion\Explorer\FileExts\{#MyAppAssocExt}\OpenWithProgids"; ValueType: string; ValueName: "{#MyAppAssocKey}"; ValueData: ""; Flags: uninsdeletevalue

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Filename: "{app}\{#MyAppExeName}"; Flags: nowait postinstall skipifsilent
