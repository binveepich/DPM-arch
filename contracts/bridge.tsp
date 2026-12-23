// Pure TypeSpec IDL model for the DPM Authoritative Desktop Bridge.
// Zero emitters, zero package.json, zero tspconfig.yaml, zero generated runtime code.

namespace DPM.Bridge;

alias ProfileId = string;
alias FolderId = string;
alias Sha256Hex = string;

enum RefusalCode {
  Error: "error",
  ProfileRunning: "profile_running",
  ChromiumRunning: "chromium_running",
  ChromiumLaunchFailed: "chromium_launch_failed",
  TokenInvalid: "token_invalid",
  TokenBot: "token_bot",
  TokenDuplicate: "token_duplicate",
  TokenError: "token_error",
  InvalidName: "invalid_name",
  InvalidColor: "invalid_color",
  FolderRefused: "folder_refused",
}

enum ProxyScheme {
  Http: "http",
  Https: "https",
  Socks4: "socks4",
  Socks5: "socks5",
}

enum EnvironmentPreset {
  Default: "default",
  Auto: "auto",
  Desktop: "desktop",
  DefaultDesktop: "default_desktop",
  WindowsChromium: "windows_chromium",
  LinuxChromium: "linux_chromium",
  AndroidChromium: "android_chromium",
  Custom: "custom",
  Generated: "generated",
  MobileLegacy: "mobile",
}

enum JobStatus {
  Queued: "queued",
  Running: "running",
  Completed: "completed",
  Cancelled: "cancelled",
  Failed: "failed",
}

model RefusalEnvelope {
  ok: false;
  error: {
    code: RefusalCode;
    message: string;
    profile?: {
      profile_id: ProfileId;
      display_name: string;
      stt?: int32;
    } | null;
  };
}

model ProfileDTO {
  profile_id: ProfileId;
  @minValue(1)
  @maxValue(9999)
  stt: int32;
  display_name: string;
  profile_directory: string;
  folder_id?: FolderId | null;
  created_at: utcDateTime;
  last_opened_at?: utcDateTime | null;
  environment_preset: EnvironmentPreset;
  proxy_enabled: boolean;
  proxy_scheme?: ProxyScheme | null;
  proxy_host?: string | null;
  @minValue(1)
  @maxValue(65535)
  proxy_port?: int32 | null;
  status: "running" | "stopped";
}

model FolderDTO {
  @pattern("^fld_[0-9a-f]{8}$")
  id: FolderId;
  @minLength(1)
  @maxLength(30)
  name: string;
  @pattern("^#[0-9A-Fa-f]{6}$")
  color: string;
  @minValue(1)
  @maxValue(50)
  order: int32;
}

model TokenValidationDTO {
  status: "valid" | "dead" | "bot" | "error";
  email?: string | null;
  username?: string | null;
  id?: string | null;
  global_name?: string | null;
  reason?: string | null;
}

model BrowserRuntimeDTO {
  installed: boolean;
  installed_version?: string | null;
  pinned_version: string;
  previous_version?: string | null;
  auto_download: boolean;
  browser_download_active: boolean;
}

model JobSnapshotDTO {
  job_id: string;
  label?: string;
  status: JobStatus;
  active: boolean;
  completed?: int32;
  total?: int32;
  stage?: string | null;
}

union BridgeResult<T> {
  ok: T,
  refused: RefusalEnvelope,
}

interface DesktopBridgeContract {
  initializeCatalog(): BridgeResult<{ profiles: int32; initialized: boolean }>;
  listProfiles(search?: string, sort?: "stt" | "name" | "status" | "last_opened", reverse?: boolean, status?: "running" | "stopped" | null): ProfileDTO[];
  beginReorder(): { ordered_ids: ProfileId[]; base_revision: Sha256Hex };
  reorderProfiles(ordered_ids: ProfileId[], base_revision: Sha256Hex): BridgeResult<{ updated: boolean; revision: Sha256Hex }>;
  deleteProfiles(profile_ids: ProfileId[], confirmed: boolean): BridgeResult<{ deleted: int32; failed: int32; remaining: int32 }>;
  listFolders(): { folders: FolderDTO[]; revision: Sha256Hex };
  createFolder(name: string, color: string, base_revision?: Sha256Hex | null): BridgeResult<FolderDTO>;
  bulkSetProfileFolder(profile_ids: ProfileId[], folder_id?: FolderId | null, base_revision?: Sha256Hex | null): BridgeResult<{ updated: int32; revision: Sha256Hex }>;
  launchProfile(profile_id: ProfileId): BridgeResult<{ started: boolean; already_running: boolean; profile: ProfileDTO }>;
  launchBatch(profile_ids: ProfileId[], delay?: float64): { job_id: string };
  arrangeOpenWindows(profile_ids?: ProfileId[] | null): { arranged_count: int32; rows: int32; cols: int32; clamped: boolean; has_active_arrangement: boolean };
  closeProfiles(profile_ids: ProfileId[]): { closed_count: int32; already_closed_count: int32; failed_count: int32 };
  validateToken(token: string): BridgeResult<TokenValidationDTO>;
  importTokensTxt(text: string, folder_id?: FolderId | null): { job_id: string };
  checkProxy(value: string, timeout?: int32): BridgeResult<{ job_id: string }>;
  getBrowserRuntime(): BrowserRuntimeDTO;
  updateBrowserRuntime(): BridgeResult<{ job_id: string }>;
  rollbackBrowserRuntime(): BridgeResult<{ job_id: string }>;
  getJob(job_id: string): JobSnapshotDTO;
  setOptionalExtensionPolicy(extension_name: string, enabled: boolean): BridgeResult<{ updated: boolean }>;
}
