# Account Index and Search

A user has 300 profiles and a UID in the clipboard. Which profile is it? The account index answers that without opening a browser or using the network.

## Where the Answers Come From

Each profile already holds what we need in its own local data: the browser's storage and the profile's Autofill file. The index reads both and remembers, in memory, which account the profile belongs to. It works while Chromium is open.

Reading 300 profiles on every keystroke would be slow, so the index remembers the size and modification time of the files it read. While those are unchanged, it reuses the previous result. A scan started by the user ignores that memory and reads everything again. Profiles that were removed are dropped from the index.

## What Leaves the Index

Tokens stay in backend memory. The table receives a safe view of the account:

- UID, username, display name, email, phone, verification and 2FA state, and subscription type, where known.
- Whether a token was found, and where: `none`, `leveldb` (browser storage), `config` (Autofill file) or `both`.
- The session state: `local` (found, never checked), `missing`, `valid` or `dead`.
- SHA-256 digests of the tokens. They let the interface recognise a pasted token without ever receiving the stored one.

Usernames, phone numbers and the `valid` or `dead` state are not known offline. They are saved when Discord answers: during the [account sync](./accounts.md#account-sync), or when a pasted token is checked to create or update a profile.

## How a Search Works

The search box accepts anything the user pastes, including a whole line of mixed text.

1. The interface picks out complete tokens, UIDs and emails. A UID can also be read from the first part of a normal token.
2. It compares those with the rows it already has. This finds most accounts without calling the backend.
3. If the text looks like a token or part of one, it waits 110 ms for typing to stop and then asks the backend. Fragments shorter than 10 characters are not used to match mixed text.
4. The backend answers with profile IDs and reasons: `token_exact`, `token_partial`, `uid`, `email`, `username`, `global_name` or `phone`.

For example, pasting a UID that belongs to `profile_0007` returns that ID with the reason `uid`, and nothing else about the account.

## What Must Stay True in a Rebuilt Version

- No answer, log line or error contains a token, not even the one the user pasted.
- A changed file is noticed on the next read.
- An unreadable profile means "nothing found" for that profile. It does not stop the search.

## Left Out on Purpose

This page does not explain how a token is located inside browser storage. The repository is public, and that detail would help people who steal tokens more than people who study the design. A rebuilt version can use the Autofill file alone and still offer every search described here for the accounts it covers.

Contract: `lookup_profiles_by_query` and `scan_accounts_offline` in [`../contracts/bridge.openapi.yaml`](../contracts/bridge.openapi.yaml).
