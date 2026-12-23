# 01. Introduction and Goals

> arc42 Section 01 · Mapped to ISO/IEC/IEEE 42010:2022

## 1.1 Requirements Overview

**Discord Profile Manager (DPM)** is a Windows desktop application that orchestrates isolated Chromium browser profiles for multi-account Discord usage. Each profile owns an independent `--user-data-dir`, deterministic runtime environment settings, optional unauthenticated proxy routing, staged unpacked browser extensions, and metadata-only folder labels.

Detailed functional requirements, business rules, and non-functional requirements are defined in [`../01-requirements/srs.md`](../01-requirements/srs.md).

## 1.2 Quality Goals

| Priority | Quality Attribute | Target Scenario |
|---|---|---|
| **1** | **Data & Filesystem Safety** | Zero silent data corruption, zero path traversal or symlink escapes, and atomic rollback on failed writes or browser runtime swaps. |
| **2** | **Secret & Credential Hygiene** | Zero credentials persisted in application catalogs, returned across the desktop bridge, or emitted into diagnostic JSONL logs. |
| **3** | **Process & State Isolation** | Each profile executes in a strictly isolated Chromium user-data root; mutating operations fail closed whenever target Chromium processes are active. |
| **4** | **Deterministic Operability at Scale** | Support up to `9,999` profiles with single-pass process inspection, optimistic concurrency revisions, and non-blocking asynchronous jobs for batch operations. |
| **5** | **Self-Contained Runtime Lifecycle** | Automated first-run installation, cryptographic integrity verification, and single-generation rollback of the bundled Ungoogled Chromium runtime. |

## 1.3 Stakeholders

| Role | Expectations |
|---|---|
| **Desktop Operator** | Reliable, responsive Windows UI to organize, launch, tile, and maintain many isolated Discord browser sessions without manual browser setup. |
| **System Architect / Reviewer** | Clear separation of concerns between UI shell, domain services, storage boundaries, OS process supervision, and external network touchpoints. |
| **Independent Re-Implementer** | Complete, unambiguous declarative contracts, state machines, and invariants sufficient to rebuild a compatible system in any target stack. |
