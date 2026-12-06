; ============================================================================
; KIYU Print Setup - Development installer
; Inno Setup 7.1.1 (recommended; 6.7.4+ should also support the used APIs)
;
; Downloads the official, pinned QZ Tray release at install time, verifies its
; SHA-256, installs QZ silently, then provisions the KIYU development Root CA.
;
; IMPORTANT:
; - This is a DEVELOPMENT build. Do not distribute to production customers.
; - Replace the DEV CA file/name and build a separate PROD installer later.
; - Never put Root CA private keys or QZ signing private keys in this project.
; - This script intentionally stops if it finds an unrelated QZ provision.json
;   or a different authcert.override setting. It will not overwrite another
;   application's QZ provisioning or trust configuration.
; ============================================================================

#define MyAppName "KIYU Print Setup DEV"
#define MyAppVersion "0.1.1"
#define QzRelease "2.3.0"
#define QzRootCertificateFile "root-ca.crt"
#define QzSigningCertificateFile "kiyu-qz-signing-certificate.txt"
#define QzProvisionFile "provision.json"

; QZ Tray 2.3.0+1 official GitHub Release assets.
; These URLs and SHA-256 hashes are pinned intentionally. Do not resolve
; "latest" dynamically during customer installation.
#define QzX64File "qz-tray-2.3.0+1-x86_64.exe"
#define QzX64Url "https://github.com/qzind/tray/releases/download/v2.3.0/qz-tray-2.3.0%2B1-x86_64.exe"
#define QzX64Sha256 "01a8ae33da31c78f386ef8335024723f2dd2cb7d8bc44ce33079bf6bc0360011"

#define QzArm64File "qz-tray-2.3.0+1-arm64.exe"
#define QzArm64Url "https://github.com/qzind/tray/releases/download/v2.3.0/qz-tray-2.3.0%2B1-arm64.exe"
#define QzArm64Sha256 "76ce2e492779589e2a61697344ba0b871ec8ec67942c9e08c5a1c9d90f5119c5"

[Setup]
AppId={{B4C13DC0-7E01-4DE5-94C3-21B7C9380010}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher=KIYU
AppPublisherURL=https://kiyu.my.id
AppSupportURL=https://kiyu.my.id
DefaultDirName={autopf}\KIYU Print Setup

; This is a setup utility only; it does not install an uninstallable app folder.
CreateAppDir=no
Uninstallable=no
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyMemo=yes

PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible arm64
ArchitecturesInstallIn64BitMode=x64compatible arm64

OutputDir=output
OutputBaseFilename=KIYU-Print-Setup-DEV-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupLogging=yes

; The script supports QZ x64 and ARM64 installers only.

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Files]
; Small files only. QZ Tray itself is downloaded on demand from the official
; GitHub Release and is NOT embedded in this Setup executable.
Source: "provision\{#QzProvisionFile}"; Flags: dontcopy noencryption
Source: "provision\{#QzRootCertificateFile}"; Flags: dontcopy noencryption
Source: "provision\{#QzSigningCertificateFile}"; Flags: dontcopy noencryption

[Run]
; Run QZ Tray as the original interactive user, not as the elevated installer.
; QZ Tray 2.1+ configures itself to start at user login.
Filename: "{autopf}\QZ Tray\qz-tray.exe"; WorkingDir: "{autopf}\QZ Tray"; Flags: nowait runasoriginaluser

[Messages]
ButtonBack=Kembali
ButtonNext=Berikutnya
ButtonInstall=Instal
ButtonFinish=Selesai
ButtonCancel=Batal
ButtonYes=Ya
ButtonNo=Tidak
ButtonBrowse=Jelajahi
WelcomeLabel1=Selamat datang di [name]
WelcomeLabel2=KIYU akan memasang QZ Tray dan menyiapkan sertifikat kepercayaan KIYU pada komputer ini.%n%nProses ini membutuhkan koneksi internet dan izin administrator Windows.
FinishedHeadingLabel=Pengaturan KIYU Print selesai
FinishedLabel=QZ Tray dan konfigurasi KIYU telah disiapkan.%n%nKembali ke aplikasi KIYU, buka Devices & Printing, lalu hubungkan QZ Tray dan daftarkan printer.

[Code]

const
  QzMinimumMajor = 2;
  QzMinimumMinor = 2;
  QzMinimumRevision = 5;
  QzMinimumBuild = 0;

var
  QzDownloadPage: TDownloadWizardPage;
  QzDownloadUrl: String;
  QzDownloadFileName: String;
  QzDownloadSha256: String;
  QzInstallerPath: String;


procedure InitializeWizard();
begin
  QzDownloadPage := CreateDownloadPage(
    'Mengunduh QZ Tray',
    'KIYU sedang mengunduh QZ Tray resmi. Ukuran unduhan sekitar 140 MB.',
    nil
  );
  QzDownloadPage.ShowBaseNameInsteadOfUrl := True;
end;


function QzInstallDirectory(): String;
begin
  Result := ExpandConstant('{autopf}\QZ Tray');
end;


function IsQzTrayVersionCompatible(): Boolean;
var
  QzExecutable: String;
  QzConsole: String;
  Major: Word;
  Minor: Word;
  Revision: Word;
  Build: Word;
  InstalledVersion: Int64;
  MinimumVersion: Int64;
begin
  Result := False;

  QzExecutable := QzInstallDirectory() + '\qz-tray.exe';
  QzConsole := QzInstallDirectory() + '\qz-tray-console.exe';
  if not FileExists(QzExecutable) then
    Exit;
  if not FileExists(QzConsole) then
    Exit;

  if not GetVersionComponents(QzExecutable, Major, Minor, Revision, Build) then
    Exit;

  InstalledVersion := PackVersionComponents(Major, Minor, Revision, Build);
  MinimumVersion := PackVersionComponents(
    QzMinimumMajor,
    QzMinimumMinor,
    QzMinimumRevision,
    QzMinimumBuild
  );

  Result := ComparePackedVersion(InstalledVersion, MinimumVersion) >= 0;
end;


procedure SelectQzDownloadAsset();
begin
  if IsArm64 then
  begin
    QzDownloadUrl := '{#QzArm64Url}';
    QzDownloadFileName := '{#QzArm64File}';
    QzDownloadSha256 := '{#QzArm64Sha256}';
  end
  else
  begin
    QzDownloadUrl := '{#QzX64Url}';
    QzDownloadFileName := '{#QzX64File}';
    QzDownloadSha256 := '{#QzX64Sha256}';
  end;
end;


function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  QzInstallerPath := '';

  // Do not download QZ again if a compatible version is already installed.
  if IsQzTrayVersionCompatible() then
    Exit;

  SelectQzDownloadAsset();

  QzDownloadPage.Clear();
  QzDownloadPage.Add(
    QzDownloadUrl,
    QzDownloadFileName,
    QzDownloadSha256
  );

  QzDownloadPage.Show();
  try
    try
      QzDownloadPage.Download();
    except
      Result :=
        'Gagal mengunduh atau memverifikasi installer QZ Tray.' + #13#10 +
        GetExceptionMessage();
    end;
  finally
    QzDownloadPage.Hide();
  end;

  if Result <> '' then
    Exit;

  QzInstallerPath :=
    AddBackslash(ExpandConstant('{tmp}')) + QzDownloadFileName;

  if not FileExists(QzInstallerPath) then
    Result := 'Installer QZ Tray tidak ditemukan setelah proses download.';
end;


procedure StopQzTray();
var
  ResultCode: Integer;
begin
  // QZ may not be running. Ignore taskkill's exit code in that case.
  Exec(
    ExpandConstant('{sys}\taskkill.exe'),
    '/IM qz-tray.exe /T /F',
    '',
    SW_HIDE,
    ewWaitUntilTerminated,
    ResultCode
  );
end;


procedure RunChecked(
  const FileName: String;
  const Params: String;
  const WorkingDir: String;
  const StepName: String
);
var
  ResultCode: Integer;
begin
  if not Exec(
    FileName,
    Params,
    WorkingDir,
    SW_HIDE,
    ewWaitUntilTerminated,
    ResultCode
  ) then
  begin
    RaiseException(
      StepName + ' tidak dapat dijalankan. ' + SysErrorMessage(ResultCode)
    );
  end;

  if ResultCode <> 0 then
  begin
    RaiseException(
      StepName + ' gagal. Exit code: ' + IntToStr(ResultCode)
    );
  end;
end;


procedure InstallQzIfNeeded();
var
  QzConsole: String;
begin
  QzConsole := QzInstallDirectory() + '\qz-tray-console.exe';

  if IsQzTrayVersionCompatible() then
    Exit;

  if QzInstallerPath = '' then
    RaiseException('File installer QZ Tray belum tersedia.');

  WizardForm.StatusLabel.Caption := 'Menginstal QZ Tray...';
  StopQzTray();

  // Official QZ Windows installer supports /S for silent installation.
  RunChecked(
    QzInstallerPath,
    '/S',
    ExpandConstant('{tmp}'),
    'Instalasi QZ Tray'
  );

  if not FileExists(QzConsole) then
    RaiseException(
      'QZ Tray tidak ditemukan di lokasi instalasi yang diharapkan: ' + QzConsole
    );
end;


procedure ProvisionKiyuRootCa();
var
  QzDir: String;
  ProvisionDir: String;
  ProvisionJson: String;
  RootCertificatePath: String;
  PropertiesFile: String;
  TempProvisionJson: String;
  TempRootCertificate: String;
  TempSigningCertificate: String;
  SigningCertificatePath: String;
  ExistingProvisionText: AnsiString;
  ExistingPropertiesText: AnsiString;
  ProvisionHash: String;
  ExistingProvisionHash: String;
  WaitIndex: Integer;
  EscapedRoot: String;
  DuplicateAuthcert: String;
  NormalizedProperties: String;
begin
  QzDir := QzInstallDirectory();
  ProvisionDir := QzDir + '\provision';
  ProvisionJson := ProvisionDir + '\{#QzProvisionFile}';
  RootCertificatePath := ProvisionDir + '\{#QzRootCertificateFile}';
  SigningCertificatePath := ProvisionDir + '\{#QzSigningCertificateFile}';
  PropertiesFile := QzDir + '\qz-tray.properties';

  TempProvisionJson := ExpandConstant('{tmp}\{#QzProvisionFile}');
  TempRootCertificate := ExpandConstant('{tmp}\{#QzRootCertificateFile}');
  TempSigningCertificate := ExpandConstant('{tmp}\{#QzSigningCertificateFile}');

  WizardForm.StatusLabel.Caption := 'Menyiapkan KIYU Root CA...';

  ExtractTemporaryFile('{#QzProvisionFile}');
  ExtractTemporaryFile('{#QzRootCertificateFile}');
  ExtractTemporaryFile('{#QzSigningCertificateFile}');

  if not FileExists(TempProvisionJson) then
    RaiseException('File provision.json tidak ditemukan di paket installer.');

  if not FileExists(TempRootCertificate) then
    RaiseException('Public Root CA KIYU tidak ditemukan di paket installer.');

  if not FileExists(TempSigningCertificate) then
    RaiseException('Public signing certificate KIYU tidak ditemukan di paket installer.');

  if not ForceDirectories(ProvisionDir) then
    RaiseException('Tidak dapat membuat direktori QZ provisioning.');

  // Never overwrite another QZ application's provisioning instructions.
  // Re-running this exact KIYU installer is allowed when the existing JSON
  // matches the file packaged in this installer byte-for-byte.
  if FileExists(ProvisionJson) then
  begin
    if not LoadStringFromFile(ProvisionJson, ExistingProvisionText) then
      RaiseException('Tidak dapat membaca provisioning QZ yang sudah ada.');

    ProvisionHash := GetSHA256OfFile(TempProvisionJson);
    ExistingProvisionHash := GetSHA256OfFile(ProvisionJson);

    if ExistingProvisionHash <> ProvisionHash then
    begin
      RaiseException(
        'Ditemukan konfigurasi provisioning QZ lain.' + #13#10 +
        'Installer KIYU tidak akan menimpa konfigurasi tersebut.' + #13#10 +
        'Hubungi administrator untuk menggabungkan konfigurasi secara manual.'
      );
    end;
  end;

  // Do not silently replace a different custom CA override.
  if FileExists(PropertiesFile) then
  begin
    if not LoadStringFromFile(PropertiesFile, ExistingPropertiesText) then
      RaiseException('Tidak dapat membaca qz-tray.properties.');

    if (Pos('authcert.override=', ExistingPropertiesText) > 0) and
       (Pos('{#QzRootCertificateFile}', ExistingPropertiesText) = 0) then
    begin
      RaiseException(
        'QZ Tray sudah menggunakan custom Root CA lain.' + #13#10 +
        'Installer KIYU tidak akan mengganti trust certificate yang ada.'
      );
    end;
  end;

  // Save provisioning instructions only if they are not already present.
  if not FileExists(ProvisionJson) then
  begin
    if not CopyFile(TempProvisionJson, ProvisionJson, True) then
      RaiseException('Gagal menyalin provision.json ke direktori QZ Tray.');
  end;

  // The root certificate is public. It is safe to replace this KIYU-owned file
  // during a controlled certificate update using a new installer release.
  if not CopyFile(TempRootCertificate, RootCertificatePath, False) then
    RaiseException('Gagal menyalin KIYU Root CA ke direktori provisioning.');

  // Public signing certificate. QZ Tray uses this at startup to add the
  // certificate to allowed.dat, so the browser print command does not need a
  // per-job confirmation. This is public material; the private key stays on
  // the KIYU backend.
  if not CopyFile(TempSigningCertificate, SigningCertificatePath, False) then
    RaiseException('Gagal menyalin signing certificate KIYU ke direktori provisioning.');

  WizardForm.StatusLabel.Caption := 'Mengaktifkan kepercayaan KIYU Root CA...';

  StopQzTray();

  // Do not launch qz-tray-console.exe here: that wrapper opens a cmd.exe /k
  // window, which looks alarming during a silent installer. Invoke the bundled
  // JRE directly with javaw.exe (no console) and the same arguments QZ uses.
  RunChecked(
    QzDir + '\runtime\bin\javaw.exe',
    '-Xms512m -Djna.nosys=true -jar "' + QzDir + '\qz-tray.jar" certgen',
    QzDir,
    'QZ Tray certificate provisioning'
  );

  // QZ writes paths escaped in qz-tray.properties. Repeated certgen runs can
  // append the same KIYU certificate twice; keep the property idempotent.
  EscapedRoot := RootCertificatePath;
  StringChangeEx(EscapedRoot, '\', '\\', False);
  StringChangeEx(EscapedRoot, ':', '\:', False);
  DuplicateAuthcert := 'authcert.override=' + EscapedRoot + ';' + EscapedRoot;

  // QZ's Windows launcher can return before the Java process has flushed
  // qz-tray.properties. Poll instead of treating a transient missing file as a
  // failed installation.
  for WaitIndex := 1 to 40 do
  begin
    if FileExists(PropertiesFile) and LoadStringFromFile(PropertiesFile, ExistingPropertiesText) then
      if (Pos('authcert.override=', ExistingPropertiesText) > 0) and
         (Pos('{#QzRootCertificateFile}', ExistingPropertiesText) > 0) then
      begin
        NormalizedProperties := ExistingPropertiesText;
        while Pos(DuplicateAuthcert, NormalizedProperties) > 0 do
          StringChangeEx(
            NormalizedProperties,
            DuplicateAuthcert,
            'authcert.override=' + EscapedRoot,
            False
          );

        SaveStringToFile(PropertiesFile, NormalizedProperties, False);
        Exit;
      end;

    Sleep(500);
  end;

  RaiseException(
    'QZ Tray belum menulis konfigurasi authcert.override.' + #13#10 +
    'Tutup QZ Tray, lalu jalankan installer lagi.'
  );
end;


function InitializeSetup(): Boolean;
begin
  Result := IsWin64 and (IsX64OS or IsArm64);

  if not Result then
  begin
    MsgBox(
      'KIYU Print Setup saat ini mendukung Windows 64-bit Intel/AMD dan ARM64.',
      mbCriticalError,
      MB_OK
    );
  end;
end;


procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep <> ssInstall then
    Exit;

  WizardForm.StatusLabel.Caption := 'Memeriksa QZ Tray...';
  InstallQzIfNeeded();
  ProvisionKiyuRootCa();

  WizardForm.StatusLabel.Caption := 'KIYU Print Setup selesai disiapkan.';
end;
