/*
 * DPM Structurizr C4 Workspace Model (Pure Static DSL)
 * Strict guardrails: static model only, no scripting or external companions.
 */
workspace "Discord Profile Manager (DPM)" "Pure-architecture C4 model for DPM local-first desktop orchestration." {

    model {
        operator = person "Desktop Operator" "Local Windows 10/11 user managing isolated Discord Chromium profiles."

        github = softwareSystem "Upstream Chromium Release Service" "Allowlisted HTTPS release API and archive hosts for Ungoogled Chromium." "External"
        discordApi = softwareSystem "Discord Identity API" "Read-only HTTPS identity check." "External"
        proxyEndpoint = softwareSystem "Unauthenticated Proxy Endpoint" "Optional HTTP/HTTPS/SOCKS4/SOCKS5 relay without embedded credentials." "External"

        dpm = softwareSystem "Discord Profile Manager (DPM)" "Orchestrates isolated Chromium profiles, deterministic environments, extensions, and local metadata safely." {

            desktopShell = container "Desktop Presentation Shell" "Zero-privilege UI layer (StartupGate, dashboard table, dialogs, settings, error presenter)." "React SPA in WebView2 (loopback HTTP)"

            productApi = container "Authoritative Bridge & Job Manager" "Validates bridge calls, strips sensitive keys, wraps domain refusals, and schedules background jobs." "ProductAPI + JobManager" {
                refusalGate = component "Refusal Envelope Gate" "Converts expected domain errors into structured {ok: false, error} payloads."
                sanitizer = component "DTO Sanitizer" "Drops sensitive keys recursively (exempting token_line_index only)."
                jobRunner = component "Job Coordinator" "Executes batch launch, import, proxy checks, and runtime swaps asynchronously."
            }

            domainServices = container "Domain Services Layer" "Core profile, folder, account, extension, environment, proxy, launcher, runtime, and window policies." "Dependency-Injected Services" {
                profileSvc = component "ProfileService" "CRUD, contiguous 1..N STT ordering, and optimistic base_revision reorder."
                folderSvc = component "FolderService" "Metadata-only labels (max 50) with independent SHA-256 revision."
                accountSvc = component "Account & Token Service" "Local Autofill staging and bounded token validation; paced account sync."
                accountIndex = component "Account Index" "Finds a profile by UID, email, phone or token from local data; never returns tokens."
                tokenVault = component "Token Vault" "Optional plain-text local copy of all tokens, grouped by label."
                extSvc = component "ExtensionService" "Read-only source verification, staging, v2 policy, and toolbar pinning."
                launcherSvc = component "Launcher & Process Inspector" "Command assembly, 1.5s grace poll, single-pass PID-to-root matching."
                runtimeSvc = component "BrowserRuntimeService" "HTTPS allowlist download, SHA-256 check, staging extract, rollback slot."
                windowSvc = component "Window Controller" "Win32 grid tiling, DWM frame inset correction, and WM_SIZING 16:9 hook."
            }

            persistence = container "Local Storage & Safety Boundary" "Atomic JSON stores, cross-process locking, path containment guards, and redacted JSONL logs." "NTFS + OS File Locks" {
                coordinator = component "CatalogWriteCoordinator" "Layers mutation RLock, write RLock, and non-blocking OS file lock."
                pathGuard = component "checked_path Guard" "Rejects path traversal, POSIX symlinks, and NTFS reparse points."
                telemetry = component "SessionLogManager" "Append-only redacted JSONL stream (max 30 sessions)."
            }

            browserPool = container "Isolated Chromium Instances" "0..N child browser processes, each anchored to an independent --user-data-dir." "Ungoogled Chromium (Windows x64)"
        }

        operator -> desktopShell "Organizes profiles, labels, proxies, and updates"
        desktopShell -> productApi "Invokes domain operations via typed DTO bridge" "In-process RPC"
        productApi -> domainServices "Delegates validated commands and jobs"
        domainServices -> persistence "Reads/writes versioned catalogs under containment"
        launcherSvc -> browserPool "Spawns, polls startup grace, inspects PIDs, posts WM_CLOSE"
        windowSvc -> browserPool "Tiles visible Chrome_WidgetWin HWNDs" "Win32"
        runtimeSvc -> github "Checks releases and downloads verified x64 zip" "HTTPS Allowlist"
        accountSvc -> discordApi "Validates pasted tokens and reads account details" "HTTPS"
        tokenVault -> accountIndex "Reads tokens from"
        tokenVault -> persistence "Writes plain-text files"
        domainServices -> proxyEndpoint "Checks optional proxy reachability" "TCP/HTTP/SOCKS"
        browserPool -> proxyEndpoint "Routes profile traffic when enabled" "--proxy-server"
    }

    views {
        systemContext dpm "SystemContext" {
            include *
            autoLayout lr
        }

        container dpm "Containers" {
            include *
            autoLayout lr
        }

        component domainServices "DomainComponents" {
            include *
            autoLayout tb
        }

        styles {
            element "External" {
                background #4b5563
                color #ffffff
            }
            element "Person" {
                shape Person
                background #1e293b
                color #ffffff
            }
            element "Container" {
                background #334155
                color #f8fafc
            }
            element "Component" {
                background #475569
                color #f8fafc
            }
        }
    }
}
