==============================
DPM Invariant Conformance Map
==============================

Pure reStructuredText traceability matrix linking every architectural
invariant, non-functional requirement, and quality scenario to its
authoritative declarative specification files.

Business Rules & Security Invariants
====================================

.. list-table::
   :header-rows: 1
   :widths: 10 35 30 25

   * - ID
     - Invariant
     - Authoritative Contract / Schema
     - Design / Diagram Proof
   * - ``BR-01``
     - Zero credentials inside ``config/profiles.json``
     - ``contracts/schemas/profiles.schema.json`` (``safeName``)
     - ``decisions/secret-isolation.md``, ``diagrams/isolation-boundaries.d2``
   * - ``BR-02``
     - No account change, delete or runtime swap happens while the affected Chromium still runs
     - ``contracts/bridge.smithy`` (``DomainRefusalError``), ``contracts/bridge.proto``
     - ``diagrams/launch-and-lock.puml``, ``diagrams/runtime-swap.puml``
   * - ``BR-03``
     - Strict path containment and zero symlink/reparse traversal
     - ``architecture.toml`` (``[catalog]``, ``[extensions]``)
     - ``docs/crosscutting.md``, ``core/storage.md``
   * - ``BR-04``
     - No silent repair or overwrite of malformed catalogs
     - ``architecture.toml`` (``stale_write_policy``)
     - ``decisions/atomic-catalog.md``, ``core/storage.md``
   * - ``BR-05``
     - Automatic sensitive-key stripping across bridge DTOs
     - ``contracts/bridge.openapi.yaml``, ``contracts/bridge.tsp``
     - ``core/bridge.md``, ``diagrams/isolation-boundaries.d2``
   * - ``BR-06``
     - Expected domain refusals returned as structured data envelopes
     - ``contracts/bridge.openapi.yaml`` (``RefusalEnvelope``), ``contracts/bridge.proto``
     - ``decisions/desktop-bridge.md``, ``desktop/bridge-client.md``
   * - ``BR-07``
     - Account sync never bypasses a profile's proxy
     - ``architecture.toml`` (``[account_sync]``)
     - ``core/accounts.md``, ``diagrams/account-sync.mmd``
   * - ``BR-08``
     - Cached process results are for display only
     - ``docs/requirements.md``
     - ``decisions/safe-status-caching.md``, ``core/launcher.md``

Non-Functional Requirements
===========================

.. list-table::
   :header-rows: 1
   :widths: 10 35 30 25

   * - ID
     - Requirement
     - Machine-Readable Constraint
     - Architecture Module
   * - ``NFR-01``
     - Atomic crash-safe JSON persistence
     - ``architecture.toml`` (``atomic_replace_max_attempts = 5``)
     - ``core/storage.md``, ``decisions/atomic-catalog.md``
   * - ``NFR-02``
     - Three-tier locking & optimistic byte/revision concurrency
     - ``architecture.toml`` (``[concurrency]``)
     - ``diagrams/dependencies.dot``, ``decisions/independent-revisions.md``
   * - ``NFR-03``
     - Non-blocking background job execution with cancel flag
     - ``contracts/avro/job-progress.avsc``, ``contracts/events.asyncapi.yaml``
     - ``core/bridge.md``
   * - ``NFR-04``
     - Redacted machine-readable JSONL telemetry (max 30 sessions)
     - ``contracts/avro/session-log-event.avsc`` (``BACKWARD_TRANSITIVE``)
     - ``core/telemetry.md``
   * - ``NFR-05``
     - Windows 10/11 x64 host & UTC ISO-8601 determinism
     - ``architecture.toml`` (``[platform]``)
     - ``docs/constraints.md``, ``docs/topology.md``

Multi-Format Parity Rules
=========================

All interface descriptions describing the desktop bridge MUST remain
semantically synchronized across:

- ``contracts/bridge.openapi.yaml`` (OpenAPI 3.2.1)
- ``contracts/bridge.proto`` (Protobuf Edition 2024)
- ``contracts/bridge.smithy`` (Smithy 2.0 IDL)
- ``contracts/bridge.tsp`` (TypeSpec IDL)
