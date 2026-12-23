$version: "2"

namespace dpm.arch.bridge

/// Authoritative in-process desktop bridge contract for Discord Profile Manager (DPM).
/// Pure Smithy 2.0 IDL — zero build configuration, zero generated code or server stubs.
service DesktopBridge {
    version: "1.0.0"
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
    profile: ProfileRef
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
}

enum ProfileStatus {
    RUNNING = "running"
    STOPPED = "stopped"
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

structure ProfileRef {
    @required
    profile_id: String
    display_name: String
    stt: Integer
}

structure ProfileSummary {
    @required
    profile_id: String
    @required
    @range(min: 1, max: 9999)
    stt: Integer
    @required
    display_name: String
    @required
    profile_directory: String
    folder_id: String
    @required
    created_at: String
    last_opened_at: String
    @required
    environment_preset: String
    @required
    proxy_enabled: Boolean
    proxy_scheme: ProxyScheme
    proxy_host: String
    @range(min: 1, max: 65535)
    proxy_port: Integer
    @required
    status: ProfileStatus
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
}

list ProfileList {
    member: ProfileSummary
}

list FolderList {
    member: FolderSummary
}

list IdList {
    member: String
}

operation InitializeCatalog {
    output := {
        profiles: Integer
        initialized: Boolean
    }
}

@readonly
operation ListProfiles {
    input := {
        search: String
        sort: String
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
        @required
        ordered_ids: IdList
        @required
        base_revision: String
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
        updated: Boolean
        @required
        revision: String
    }
}

operation DeleteProfiles {
    input := {
        @required
        profile_ids: IdList
        @required
        confirmed: Boolean
    }
    output := {
        deleted: Integer
        failed: Integer
        remaining: Integer
    }
}

@readonly
operation ListFolders {
    output := {
        @required
        folders: FolderList
        @required
        revision: String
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
        updated: Integer
        revision: String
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
        profile: ProfileSummary
    }
}

operation LaunchBatch {
    input := {
        @required
        profile_ids: IdList
        @range(min: 0)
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
        email: String
        username: String
        id: String
        global_name: String
        reason: String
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
        @required
        value: String
        @range(min: 1, max: 60)
        timeout: Integer
    }
    output := {
        @required
        job_id: String
    }
}

@readonly
operation GetBrowserRuntime {
    output := {
        @required
        installed: Boolean
        installed_version: String
        @required
        pinned_version: String
        previous_version: String
        @required
        auto_download: Boolean
        @required
        browser_download_active: Boolean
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
        label: String
        @required
        status: JobStatus
        @required
        active: Boolean
        completed: Integer
        total: Integer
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
        updated: Boolean
    }
}
