---
status: accepted
date: 2026-12-29
---

# Reuse Results Only When They Are Proven Unchanged

## The Problem

The table asks which profiles are running every 4 seconds, and every 2 seconds while a batch runs. With 360 profiles, each answer took about 835 ms. Most of that time went into repeating work: validating a catalog that had not changed, resolving the same folders, and reading the same process command lines.

## Options

1. **Ask less often.** Simple, but the table shows old information for longer.
2. **Keep results for a fixed time.** Fast, but nothing proves that a result is still right.
3. **Reuse a result only when something proves it is unchanged.**

## The Decision

Option 3. How far a result may be reused depends on how strong its proof is.

| Reused result | Why it is still right | Used by |
|---|---|---|
| Catalog validation | The file's bytes are identical to the bytes that passed | Every read, including before a launch or a change |
| Folder path that passed the safety check | Same stored path, within one run of the app | Validating and saving the catalog |
| A process's profile folder | A command line cannot change while its process lives; a reused process ID is detected | Showing status only |
| A resolved profile folder | The profile ID and its stored path are the same, and the folder still exists | Showing status only |

Two things are **always checked again**:

1. **The running processes,** before a launch, a delete, or a change to the profile's login or token. A new browser may have started since the last look. A wrong answer here can damage a profile; in the table it corrects itself at the next refresh.
2. **The profile's own folder,** before a launch, a delete, or a change to the profile's name, account, environment or proxy. Someone may have replaced it with a link to another place. Labels and table order do not use the folder, so they do not check it.

Renaming a profile, changing its label or position, and changing its environment or proxy are allowed while its browser is open, so they do not ask whether it is running. They change the catalog, not the browser's files.

Catalog validation is different. Its result depends mostly on the bytes, so identical bytes give the same answer. The part that depends on the disk, the profile's folder, is checked again as described above.

## Consequences

- **Good:** measured with 360 profiles on one machine, a status refresh went from about 835 ms to 15 ms, and loading the full list from about 1023 ms to 193 ms.
- **Good:** an edit made outside the app changes the bytes, so it is validated as before.
- **Bad:** there are now two ways to ask "is it running?", and a developer must choose the right one. The rule: if the answer allows a launch, a delete or an account change, read the processes again.
