# Local Token Vault

> **The vault is plain text.** Anyone who can read its folder can use the accounts in it.

Some users need their tokens outside the app, sorted by the labels they already use. Before the vault, they exported by hand and the files went stale at once. The vault is a local folder that the app refreshes after most changes.

## What It Contains

Each profile contributes one token, even if several accounts were used in its browser. It is written twice: once in a complete list, and once under its label. Profiles without a label have their own group. Each list exists as tokens only, as a detailed text table, and as JSON. A small manifest records when the vault was written and how many accounts each label holds.

Passwords and 2FA secrets are never written there.

## When It Is Written

It does not exist on a fresh install. Four actions create it:

| Action | Creates the vault |
|---|---|
| Sync the vault | Always |
| Scan accounts | By default; the caller can switch it off |
| Sync accounts with Discord | By default; the caller can switch it off |
| Open the vault folder | When it does not exist yet |

**Each of them writes the tokens of all profiles**, even if the user selected only one profile to sync. This surprises people, so an interface should say it next to the button.

Once the manifest exists, most changes refresh the vault: a new, edited or deleted profile, a token import, a new, renamed or deleted label, a profile moved to another label.

Some changes do not: a bulk import of email accounts, a new table order, or signing in to another account inside the browser. The vault then stays as it was until the next refresh, so check its date before relying on it.

If that automatic refresh fails, the original action still succeeds and a warning is logged. The vault then stays out of date until the next refresh.

## How It Is Written

- Each file is replaced atomically, so a reader never sees half a file. The vault as a whole is not one transaction: during a refresh, one file can be newer than another.
- Label names become folder names. Unsafe characters are removed, the name is limited to 80 characters, and a second label with the same result gets a short suffix.
- Folders of renamed or deleted labels are removed. Do not keep your own files inside the label area.
- Every path must stay inside the vault. A request to open a folder outside it is refused.

## What Still Holds

The catalog, bridge answers and logs contain no tokens. The summary shown in the interface has counts, label names and folder locations. The vault is excluded from version control and from the clean export of the source code.

There is no command to remove the vault. Deleting the folder stops the automatic refresh until one of the four actions creates it again.

Why it is built this way: [`../decisions/local-token-vault.md`](../decisions/local-token-vault.md).
