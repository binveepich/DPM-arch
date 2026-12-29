// Pure TypeSpec IDL model for the DPM Authoritative Desktop Bridge.
// Zero emitters, zero package.json, zero tspconfig.yaml, zero generated runtime code.

namespace DPM.Bridge;

alias ProfileId = string;
alias FolderId = string;
alias Sha256Hex = string;
/** Returned as plain text, not inside an object. */
alias JobId = string;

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
  FolderNotFound: "folder_not_found",
  DuplicateName: "duplicate_name",
  LimitReached: "limit_reached",
  InvalidOrder: "invalid_order",
  StaleRevision: "stale_revision",
  UnknownProfileId: "unknown_profile_id",
  InvalidProfileIds: "invalid_profile_ids",
  DuplicateProfileIds: "duplicate_profile_ids",
  EmptySelection: "empty_selection",
  BatchInProgress: "batch_in_progress",
  BackupFailed: "backup_failed",
  ReorderRefused: "reorder_refused",
}

enum ProxyScheme {
  Http: "http",
  Https: "https",
  Socks4: "socks4",
  Socks5: "socks5",
}

enum ProfileStatus {
  Running: "Running",
  Closed: "Closed",
  Error: "Error",
}

enum JobStatus {
  Queued: "queued",
  Running: "running",
  Completed: "completed",
  Cancelled: "cancelled",
  Failed: "failed",
}

/** Names the profile a refusal is about. Not a full table row. */
model ProfileReference {
  profile_id: ProfileId;
  name: string;
  @pattern("^[0-9]{4,}$")
  stt: string;
}

model RefusalEnvelope {
  ok: false;
  error: {
    code: RefusalCode;
    message: string;
    profile?: ProfileReference;
  };
}

model DiscordAccountView {
  uid: string | null;
  username: string | null;
  global_name: string | null;
  email: string | null;
  phone: string | null;
  verified: boolean | null;
  mfa_enabled: boolean | null;
  premium_type: int32 | null;
  has_auth: boolean;
  auth_source: "none" | "leveldb" | "config" | "both";
  auth_status: "local" | "missing" | "valid" | "dead";
  /** SHA-256 digests. Never the token. */
  auth_digests: Sha256Hex[];
  synced_at: string | null;
}

model ProfileRow {
  profile_id: ProfileId;
  /** Table position padded to four digits, such as "0001". */
  @pattern("^[0-9]{4,}$")
  stt: string;
  name: string;
  folder_id: FolderId | null;
  /** Email shown in the table. */
  account: string | null;
  has_account: boolean;
  discord: DiscordAccountView;
  environment: { preset: string; label: string; ...Record<unknown> };
  proxy: { enabled: boolean; scheme: ProxyScheme | null; host: string | null; port: int32 | null };
  status: ProfileStatus;
  last_opened: string | null;
  created_at: utcDateTime;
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
  count?: int32;
}

model FolderSnapshot {
  ok: true;
  folders: FolderDTO[];
  folder?: FolderDTO;
  backup?: string | null;
  unassigned_count: int32;
  total_profiles: int32;
  revision: Sha256Hex;
  palette: string[];
}

/** Every other outcome is a refusal. */
model TokenValidationDTO {
  ok: true;
  status: "valid";
  email: string;
  email_masked: string;
}

alias MatchReason = "token_exact" | "token_partial" | "uid" | "email" | "username" | "global_name" | "phone";

model AccountLookupResult {
  ok: true;
  matched_ids: ProfileId[];
  matches: Record<MatchReason[]>;
  has_auth_input: boolean;
  uids: string[];
  emails: string[];
}

/** Counts, label names and folder locations. Never contains token values. */
model TokenVaultSummary {
  exists: boolean;
  synced_at: string | null;
  total_profiles: int32;
  total_with_auth: int32;
  marks: { folder_id: FolderId | null; name: string; dir_name: string; profile_count: int32; auth_count: int32 }[];
}

model AccountScanResult {
  ok: true;
  total: int32;
  with_uid: int32;
  with_auth: int32;
  with_email: int32;
  updated: int32;
  profiles: ProfileRow[];
  vault: TokenVaultSummary;
}

/** Result of a finished discord-sync job. */
model DiscordSyncReport {
  total: int32;
  synced: int32;
  dead: int32;
  skipped: int32;
  missing_auth: int32;
  failed: int32;
  cancelled: boolean;
  errors: { profile_id: ProfileId; name: string; reason: string }[];
  profiles: ProfileRow[];
  vault: TokenVaultSummary;
}

model ExtensionState {
  name: string;
  display_name: string;
  available: boolean;
  required: boolean;
  enabled: boolean;
}

model ExtensionPolicyDTO {
  required: ExtensionState[];
  optional: ExtensionState[];
  quarantined: Record<unknown>[];
}

model BrowserRuntimeDTO {
  installed: boolean;
  installed_version: string | null;
  installed_tag: string | null;
  pinned_tag: string;
  update_target: string;
  auto_download: boolean;
  previous: { present: boolean; tag: string | null; version: string | null };
  last_check: Record<unknown> | null;
  job: Record<unknown> | null;
}

model JobSnapshotDTO {
  job_id: JobId;
  /** batch-launch, account-import, token-import, proxy-check, discord-sync, or display text for browser runtime jobs. */
  label: string;
  status: JobStatus;
  /** Each job may add fields, such as stage or the sync counters. */
  progress: { completed: int32; total: int32; ...Record<unknown> };
  result: unknown;
  error: string | null;
  cancel_requested: boolean;
}

union BridgeResult<T> {
  ok: T,
  refused: RefusalEnvelope,
}

interface DesktopBridgeContract {
  initializeCatalog(): BridgeResult<{ profiles: int32 }>;
  listProfiles(search?: string, sort?: "stt" | "id" | "name" | "account" | "status" | "last_opened", reverse?: boolean, status?: ProfileStatus | null): BridgeResult<ProfileRow[]>;
  beginReorder(): BridgeResult<{ ok: true; order: ProfileId[]; revision: Sha256Hex }>;
  reorderProfiles(ordered_ids: ProfileId[], base_revision: Sha256Hex): BridgeResult<{ ok: true; moved: int32; written: boolean; backup: string | null; revision: Sha256Hex; order: { profile_id: ProfileId; stt: string }[] }>;
  deleteProfiles(profile_ids: ProfileId[], confirmed: boolean): BridgeResult<{ requires_confirmation: boolean; requested: int32; deleted: int32; failed: int32; deleted_profile_ids?: ProfileId[] }>;
  listFolders(): BridgeResult<FolderSnapshot>;
  createFolder(name: string, color: string, base_revision?: Sha256Hex | null): BridgeResult<FolderSnapshot>;
  bulkSetProfileFolder(profile_ids: ProfileId[], folder_id?: FolderId | null, base_revision?: Sha256Hex | null): BridgeResult<FolderSnapshot & { changed: int32; written: boolean; updated_profile_ids: ProfileId[]; profiles?: ProfileRow[] }>;
  launchProfile(profile_id: ProfileId): BridgeResult<{ started: boolean; already_running: boolean; profile: ProfileRow }>;
  launchBatch(profile_ids: ProfileId[], delay?: float64): BridgeResult<JobId>;
  arrangeOpenWindows(profile_ids?: ProfileId[] | null): BridgeResult<{ ok: true; arranged_count: int32; tiled_count: int32; rows: int32; cols: int32; clamped: boolean; has_active_arrangement: boolean }>;
  closeProfiles(profile_ids: ProfileId[]): BridgeResult<{ ok: true; closed_count: int32; already_closed_count: int32; failed_count: int32; has_active_arrangement: boolean; profiles: ProfileRow[] }>;
  validateToken(token: string): BridgeResult<TokenValidationDTO>;
  importTokensTxt(text: string, folder_id?: FolderId | null): BridgeResult<JobId>;
  checkProxy(value: string | Record<unknown>, timeout?: int32): BridgeResult<JobId>;
  getBrowserRuntime(): BridgeResult<BrowserRuntimeDTO>;
  updateBrowserRuntime(): BridgeResult<JobId>;
  rollbackBrowserRuntime(): BridgeResult<JobId>;
  lookupProfilesByQuery(query: string): BridgeResult<AccountLookupResult>;
  scanAccountsOffline(sync_vault?: boolean = true): BridgeResult<AccountScanResult>;
  /** Pause is clamped to 0.2..15 seconds. sync_vault writes the tokens of all profiles, not only the selected ones. */
  startDiscordAccountSync(profile_ids?: ProfileId[] | null, only_missing?: boolean = true, delay_seconds?: float64 = 1.2, sync_vault?: boolean = true): BridgeResult<JobId>;
  getTokenVaultSummary(): BridgeResult<TokenVaultSummary>;
  syncTokenVault(): BridgeResult<TokenVaultSummary>;
  openTokenVaultFolder(scope?: "root" | "all" | "by_mark" = "root", dir_name?: string | null): BridgeResult<{ ok: true; opened: true; path: string }>;
  /** The only operation without refusals: an unknown job ID raises an error. */
  getJob(job_id: JobId): JobSnapshotDTO;
  setOptionalExtensionPolicy(extension_name: string, enabled: boolean): BridgeResult<ExtensionPolicyDTO>;
}
