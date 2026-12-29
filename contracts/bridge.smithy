$version: "2"

namespace dpm.arch.bridge

/// Authoritative in-process desktop bridge contract for Discord Profile Manager (DPM).
/// Pure Smithy 2.0 IDL — zero build configuration, zero generated code or server stubs.
/// Every operation that starts a job sends job_id as plain text, not inside an object.
/// Every operation except GetJob can refuse; an unknown job ID raises an error instead.
service DesktopBridge {
    version: "2.0.0"
    operations: [
        InitializeCatalog,
        ListProfiles,
        BeginReorder,
        ReorderProfiles,
        DeleteProfiles,
        ListFolders,
        CreateFolder,
        BulkAssignFolder,
        LaunchProfile,
        LaunchBatch,
        ArrangeOpenWindows,
        CloseProfiles,
        ValidateToken,
        ImportTokensBatch,
        CheckProxy,
        GetBrowserRuntime,
        UpdateBrowserRuntime,
        RollbackBrowserRuntime,
        LookupProfiles,
        ScanAccounts,
        StartDiscordSync,
        GetTokenVaultSummary,
        SyncTokenVault,
        OpenTokenVault,
        GetJob,
        SetOptionalExtensionPolicy
    ]
    errors: [DomainRefusalError]
}

@error("client")
structure DomainRefusalError {
    @required
    code: RefusalCode
    @required
    message: String
    profile: ProfileReference
}

/// Names the profile a refusal is about. Not a full table row.
structure ProfileReference {
    @required
    profile_id: String
    @required
    name: String
    @required
    @pattern("^[0-9]{4,}$")
    stt: String
}

enum ProfileSort {
    STT = "stt"
    ID = "id"
    NAME = "name"
    ACCOUNT = "account"
    STATUS = "status"
    LAST_OPENED = "last_opened"
}

enum RefusalCode {
    ERROR = "error"
    PROFILE_RUNNING = "profile_running"
    CHROMIUM_RUNNING = "chromium_running"
    CHROMIUM_LAUNCH_FAILED = "chromium_launch_failed"
    TOKEN_INVALID = "token_invalid"
    TOKEN_BOT = "token_bot"
    TOKEN_DUPLICATE = "token_duplicate"
    TOKEN_ERROR = "token_error"
    INVALID_NAME = "invalid_name"
    INVALID_COLOR = "invalid_color"
    FOLDER_REFUSED = "folder_refused"
    FOLDER_NOT_FOUND = "folder_not_found"
    DUPLICATE_NAME = "duplicate_name"
    LIMIT_REACHED = "limit_reached"
    INVALID_ORDER = "invalid_order"
    STALE_REVISION = "stale_revision"
    UNKNOWN_PROFILE_ID = "unknown_profile_id"
    INVALID_PROFILE_IDS = "invalid_profile_ids"
    DUPLICATE_PROFILE_IDS = "duplicate_profile_ids"
    EMPTY_SELECTION = "empty_selection"
    BATCH_IN_PROGRESS = "batch_in_progress"
    BACKUP_FAILED = "backup_failed"
    REORDER_REFUSED = "reorder_refused"
}

enum ProfileStatus {
    RUNNING = "Running"
    CLOSED = "Closed"
    ERROR = "Error"
}

enum ProxyScheme {
    HTTP = "http"
    HTTPS = "https"
    SOCKS4 = "socks4"
    SOCKS5 = "socks5"
}

enum JobStatus {
    QUEUED = "queued"
    RUNNING = "running"
    COMPLETED = "completed"
    CANCELLED = "cancelled"
    FAILED = "failed"
}

enum AuthStatus {
    LOCAL = "local"
    MISSING = "missing"
    VALID = "valid"
    DEAD = "dead"
}

enum AuthSource {
    NONE = "none"
    LEVELDB = "leveldb"
    CONFIG = "config"
    BOTH = "both"
}

enum MatchReason {
    TOKEN_EXACT = "token_exact"
    TOKEN_PARTIAL = "token_partial"
    UID = "uid"
    EMAIL = "email"
    USERNAME = "username"
    GLOBAL_NAME = "global_name"
    PHONE = "phone"
}

structure DiscordAccountView {
    uid: String
    username: String
    global_name: String
    email: String
    phone: String
    verified: Boolean
    mfa_enabled: Boolean
    premium_type: Integer
    @required
    has_auth: Boolean
    @required
    auth_source: AuthSource
    @required
    auth_status: AuthStatus
    /// SHA-256 hex. Never the token.
    @required
    auth_digests: IdList
    synced_at: String
}

structure EnvironmentView {
    @required
    preset: String
    @required
    label: String
}

structure ProxyView {
    @required
    enabled: Boolean
    scheme: ProxyScheme
    host: String
    @range(min: 1, max: 65535)
    port: Integer
}

structure ProfileRow {
    @required
    profile_id: String
    /// Table position padded to four digits, such as "0001".
    @required
    @pattern("^[0-9]{4,}$")
    stt: String
    @required
    name: String
    folder_id: String
    /// Email shown in the table.
    account: String
    @required
    has_account: Boolean
    @required
    discord: DiscordAccountView
    @required
    environment: EnvironmentView
    @required
    proxy: ProxyView
    @required
    status: ProfileStatus
    last_opened: String
    @required
    created_at: String
}

structure FolderSummary {
    @required
    @pattern("^fld_[0-9a-f]{8}$")
    id: String
    @required
    @length(min: 1, max: 30)
    name: String
    @required
    @pattern("^#[0-9A-Fa-f]{6}$")
    color: String
    @required
    @range(min: 1, max: 50)
    order: Integer
    count: Integer
}

list ProfileList {
    member: ProfileRow
}

list FolderList {
    member: FolderSummary
}

list IdList {
    member: String
}

list OrderedPositionList {
    member: OrderedPosition
}

structure OrderedPosition {
    @required
    profile_id: String
    @required
    stt: String
}

operation InitializeCatalog {
    output := {
        @required
        profiles: Integer
    }
}

@readonly
operation ListProfiles {
    input := {
        search: String
        /// Defaults to stt.
        sort: ProfileSort
        reverse: Boolean
        status: ProfileStatus
    }
    output := {
        @required
        profiles: ProfileList
    }
}

@readonly
operation BeginReorder {
    output := {
        /// Profile IDs in table order.
        @required
        order: IdList
        /// Send back as base_revision.
        @required
        revision: String
    }
}

@idempotent
operation ReorderProfiles {
    input := {
        @required
        ordered_ids: IdList
        @required
        base_revision: String
    }
    output := {
        @required
        moved: Integer
        /// False when the order did not change.
        @required
        written: Boolean
        backup: String
        @required
        revision: String
        @required
        order: OrderedPositionList
    }
}

/// Closes browsers that this run of the app started. A profile whose browser is still open is kept.
operation DeleteProfiles {
    input := {
        @required
        profile_ids: IdList
        @required
        confirmed: Boolean
    }
    output := {
        /// True when confirmed was not sent; nothing is deleted.
        @required
        requires_confirmation: Boolean
        @required
        requested: Integer
        @required
        deleted: Integer
        @required
        failed: Integer
        deleted_profile_ids: IdList
    }
}

@readonly
operation ListFolders {
    output := {
        @required
        folders: FolderList
        @required
        unassigned_count: Integer
        @required
        total_profiles: Integer
        @required
        revision: String
        @required
        palette: IdList
    }
}

operation CreateFolder {
    input := {
        @required
        @length(min: 1, max: 30)
        name: String
        @required
        @pattern("^#[0-9A-Fa-f]{6}$")
        color: String
        base_revision: String
    }
    output := {
        @required
        folder: FolderSummary
        backup: String
        @required
        folders: FolderList
        @required
        unassigned_count: Integer
        @required
        total_profiles: Integer
        @required
        revision: String
        @required
        palette: IdList
    }
}

operation BulkAssignFolder {
    input := {
        @required
        profile_ids: IdList
        folder_id: String
        base_revision: String
    }
    output := {
        @required
        changed: Integer
        @required
        written: Boolean
        @required
        updated_profile_ids: IdList
        profiles: ProfileList
        @required
        folders: FolderList
        @required
        unassigned_count: Integer
        @required
        total_profiles: Integer
        @required
        revision: String
        @required
        palette: IdList
    }
}

operation LaunchProfile {
    input := {
        @required
        profile_id: String
    }
    output := {
        started: Boolean
        already_running: Boolean
        profile: ProfileRow
    }
}

operation LaunchBatch {
    input := {
        @required
        profile_ids: IdList
        @range(min: 0, max: 60)
        delay: Double
    }
    output := {
        @required
        job_id: String
    }
}

operation ArrangeOpenWindows {
    input := {
        profile_ids: IdList
    }
    output := {
        arranged_count: Integer
        tiled_count: Integer
        rows: Integer
        cols: Integer
        clamped: Boolean
        has_active_arrangement: Boolean
    }
}

operation CloseProfiles {
    input := {
        @required
        profile_ids: IdList
    }
    output := {
        closed_count: Integer
        already_closed_count: Integer
        failed_count: Integer
        has_active_arrangement: Boolean
        profiles: ProfileList
    }
}

operation ValidateToken {
    input := {
        @required
        @sensitive
        @length(min: 20, max: 200)
        token: String
    }
    output := {
        @required
        status: String
        @required
        email: String
        @required
        email_masked: String
    }
}

operation ImportTokensBatch {
    input := {
        @required
        @sensitive
        text: String
        folder_id: String
    }
    output := {
        @required
        job_id: String
    }
}

operation CheckProxy {
    input := {
        /// Text such as host:port, or an object with the proxy fields.
        @required
        value: Document
        @range(min: 1, max: 60)
        timeout: Integer
    }
    output := {
        @required
        job_id: String
    }
}

@readonly
operation LookupProfiles {
    input := {
        /// May contain a token. Never logged or returned.
        @required
        @sensitive
        query: String
    }
    output := {
        @required
        matched_ids: IdList
        @required
        matches: MatchMap
        @required
        has_auth_input: Boolean
        uids: IdList
        emails: IdList
    }
}

map MatchMap {
    key: String
    value: MatchReasonList
}

list MatchReasonList {
    member: MatchReason
}

operation ScanAccounts {
    input := {
        /// Defaults to true.
        sync_vault: Boolean
    }
    output := {
        @required
        total: Integer
        @required
        with_uid: Integer
        @required
        with_auth: Integer
        @required
        with_email: Integer
        @required
        updated: Integer
        @required
        profiles: ProfileList
        @required
        vault: TokenVaultSummary
    }
}

/// The finished job's result is a DiscordSyncReport.
operation StartDiscordSync {
    input := {
        /// Omitted means every profile.
        profile_ids: IdList
        /// Defaults to true.
        only_missing: Boolean
        /// Defaults to 1.2; clamped to 0.2..15.
        delay_seconds: Double
        /// Defaults to true; writes the tokens of all profiles, not only the selected ones.
        sync_vault: Boolean
    }
    output := {
        @required
        job_id: String
    }
}

structure DiscordSyncReport {
    @required
    total: Integer
    @required
    synced: Integer
    @required
    dead: Integer
    @required
    skipped: Integer
    @required
    missing_auth: Integer
    @required
    failed: Integer
    @required
    cancelled: Boolean
    @required
    errors: SyncErrorList
    @required
    profiles: ProfileList
    @required
    vault: TokenVaultSummary
}

list SyncErrorList {
    member: SyncError
}

structure SyncError {
    @required
    profile_id: String
    @required
    name: String
    @required
    reason: String
}

/// Counts, label names and folder locations. Never contains token values.
structure TokenVaultSummary {
    @required
    exists: Boolean
    synced_at: String
    @required
    total_profiles: Integer
    @required
    total_with_auth: Integer
    @required
    marks: VaultGroupList
}

list VaultGroupList {
    member: VaultGroup
}

structure VaultGroup {
    /// Absent for the group without a label.
    folder_id: String
    @required
    name: String
    /// Send to OpenTokenVault to open this group.
    @required
    dir_name: String
    @required
    profile_count: Integer
    @required
    auth_count: Integer
}

@readonly
operation GetTokenVaultSummary {
    output: TokenVaultSummary
}

/// Creates or rebuilds the plain-text vault on disk.
operation SyncTokenVault {
    output: TokenVaultSummary
}

/// Creates the vault first when it does not exist.
operation OpenTokenVault {
    input := {
        /// root, all or by_mark. Defaults to root.
        scope: String
        /// Refused when it leads outside the vault.
        dir_name: String
    }
    output := {
        @required
        opened: Boolean
        path: String
    }
}

structure PreviousRuntime {
    @required
    present: Boolean
    tag: String
    version: String
}

@readonly
operation GetBrowserRuntime {
    output := {
        @required
        installed: Boolean
        installed_version: String
        installed_tag: String
        @required
        pinned_tag: String
        @required
        update_target: String
        @required
        auto_download: Boolean
        @required
        previous: PreviousRuntime
        last_check: Document
        job: Document
    }
}

operation UpdateBrowserRuntime {
    output := {
        @required
        job_id: String
    }
}

operation RollbackBrowserRuntime {
    output := {
        @required
        job_id: String
    }
}

@readonly
operation GetJob {
    input := {
        @required
        job_id: String
    }
    output := {
        @required
        job_id: String
        /// batch-launch, account-import, token-import, proxy-check, discord-sync,
        /// or display text for browser runtime jobs.
        @required
        label: String
        @required
        status: JobStatus
        /// Holds completed and total; each job may add fields.
        @required
        progress: Document
        result: Document
        error: String
        @required
        cancel_requested: Boolean
    }
}

operation SetOptionalExtensionPolicy {
    input := {
        @required
        extension_name: String
        @required
        enabled: Boolean
    }
    output := {
        @required
        required: ExtensionStateList
        @required
        optional: ExtensionStateList
        @required
        quarantined: QuarantinedList
    }
}

list QuarantinedList {
    member: Document
}

list ExtensionStateList {
    member: ExtensionState
}

structure ExtensionState {
    @required
    name: String
    @required
    display_name: String
    @required
    available: Boolean
    @required
    required: Boolean
    @required
    enabled: Boolean
}
