# GnuPG: keys, signatures and encryption

GnuPG (`gpg`) signs and encrypts files with OpenPGP keys. Nix installs it on
each Mac from `modules/home/cli.nix`.

The package contains three parts that work together:

| Part | Purpose |
|---|---|
| `gpg` | The command that you run |
| `gpg-agent` | Keeps the private keys and asks for the passphrase. `gpg` starts it when it is necessary |
| `pinentry-mac` | The macOS dialog that asks for the passphrase |

The keys and the settings are in `~/.gnupg`. This directory is not in the
repository, and each Mac has its own. Do not put a private key in the
repository.

To make sure that `gpg` comes from Nix, run `which -a gpg`:

```console
$ which -a gpg
/etc/profiles/per-user/alice/bin/gpg
$ gpg --version | head -1
gpg (GnuPG) 2.4.9
```

## Create a key

Give your name, your email address and the time until the key expires:

```bash
gpg --quick-generate-key "Alice Example <alice@example.com>" default default 2y
```

A dialog asks for a new passphrase. The passphrase protects the private key on
the disk. `gpg` then makes a primary key that signs and a subkey that encrypts.

To see the result, list the private keys:

```console
$ gpg --list-secret-keys --keyid-format long
/Users/alice/.gnupg/pubring.kbx
-------------------------------
sec   ed25519/A9EB04B1CFA73C40 2026-12-30 [SC] [expires: 2028-12-29]
      D0A647CBB36A1AB867197263A9EB04B1CFA73C40
uid                 [ultimate] Alice Example <alice@example.com>
ssb   cv25519/615DE4746EECE26E 2026-12-30 [E] [expires: 2028-12-29]
```

The line of 40 characters is the fingerprint. It identifies the key. The
letters in brackets show the use of each key: `S` signs, `C` certifies other
keys and `E` encrypts.

In the commands of this guide, you can identify a key by its fingerprint or by
its email address.

To move the expiry date of a key, give the fingerprint and the new time:

```bash
gpg --quick-set-expire D0A647CBB36A1AB867197263A9EB04B1CFA73C40 2y
```

## Exchange public keys

Other persons use your public key to examine your signatures and to encrypt
files for you. Write the public key to a file and send that file:

```bash
gpg --armor --export alice@example.com > alice.asc
```

The file is text. It starts with this line:

```text
-----BEGIN PGP PUBLIC KEY BLOCK-----
```

To add the public key of a different person, import the file that the person
sent:

```bash
gpg --import bob.asc
gpg --list-keys
```

Before you use an imported key, compare its fingerprint with the fingerprint
that the owner gives you through a different channel:

```bash
gpg --fingerprint bob@example.com
```

## Sign a file and examine a signature

A detached signature is a small file next to the original file. The original
file does not change.

```console
$ gpg --detach-sign --armor notes.txt
$ ls
notes.txt
notes.txt.asc
```

To examine a signature, give the signature file and then the original file:

```console
$ gpg --verify notes.txt.asc notes.txt
gpg: Signature made Wed Dec 30 17:47:41 2026 CET
gpg:                using EDDSA key D0A647CBB36A1AB867197263A9EB04B1CFA73C40
gpg: Good signature from "Alice Example <alice@example.com>" [ultimate]
```

If the file changed after the signature, `gpg` shows `BAD signature` and its
exit status is 1:

```console
$ gpg --verify notes.txt.asc changed.txt
gpg: Signature made Wed Dec 30 17:47:41 2026 CET
gpg:                using EDDSA key D0A647CBB36A1AB867197263A9EB04B1CFA73C40
gpg: BAD signature from "Alice Example <alice@example.com>" [ultimate]
$ echo $?
1
```

### Example: examine a download

Many projects publish a signature file with each release. Do these steps:

1. Download the release file and its signature file (`.asc` or `.sig`).
2. Import the public key of the project. Get the key from the website of the
   project:

   ```bash
   gpg --import project-release-key.asc
   ```

3. Compare the fingerprint of the key with the fingerprint on the website:

   ```bash
   gpg --fingerprint
   ```

4. Examine the signature:

   ```bash
   gpg --verify tool-1.2.tar.gz.asc tool-1.2.tar.gz
   ```

The result must contain `Good signature`. `gpg` also shows the warning `This
key is not certified with a trusted signature` for a key that you imported but
did not sign. The warning is not an error. Step 3 is the check that the key is
correct.

## Encrypt and decrypt a file

To encrypt a file for a person, you must have the public key of that person.
Give the person as the recipient:

```console
$ gpg --encrypt --recipient alice@example.com notes.txt
$ ls
notes.txt
notes.txt.gpg
```

Only the private key of the recipient can decrypt `notes.txt.gpg`. To also
read the file yourself, add your own key as a second `--recipient`.

To decrypt a file, give the name of the output file:

```bash
gpg --output notes.txt --decrypt notes.txt.gpg
```

Without `--output`, `gpg` writes the text to the terminal:

```console
$ gpg --decrypt notes.txt.gpg
gpg: encrypted with cv25519 key, ID 615DE4746EECE26E, created 2026-12-30
      "Alice Example <alice@example.com>"
release notes
```

To encrypt a file with a passphrase and no key, use `--symmetric`:

```bash
gpg --symmetric notes.txt
```

## Sign Git commits

Git can sign each commit with your key. The key is different on each Mac, thus
the setting goes into the Git file of the Mac and not into this repository.
[git.md](git.md#identity-one-file-on-each-mac) describes that file.

```bash
git config --file ~/.config/git/local user.signingkey D0A647CBB36A1AB867197263A9EB04B1CFA73C40
git config --file ~/.config/git/local commit.gpgsign true
```

The email address of the key must be the email address that Git uses for the
commit.

To see the signature of the last commit, run this command:

```console
$ git log --show-signature -1
commit 2dd76a9532f99a924519ebce27f1d4a06b590ced
gpg: Signature made Wed Dec 30 17:47:57 2026 CET
gpg:                using EDDSA key D0A647CBB36A1AB867197263A9EB04B1CFA73C40
gpg: Good signature from "Alice Example <alice@example.com>" [ultimate]
Author: Alice Example <alice@example.com>
Date:   Wed Dec 30 17:47:57 2026 +0100

    Add a file
```

For GitHub to show the commits as verified, add the public key to your account
(Settings, then "SSH and GPG keys"). This command copies the key:

```bash
gpg --armor --export alice@example.com | pbcopy
```

## Keep a backup of the private key

A new Mac does not get your keys from this repository. Write the private key
to a file, and keep that file in a password manager or on an encrypted disk:

```bash
gpg --armor --export-secret-keys alice@example.com > alice-private.asc
```

The file keeps the passphrase protection of the key. To put the key on a
different Mac, import the file there and then set the trust of your own key to
`ultimate`:

```bash
gpg --import alice-private.asc
gpg --edit-key alice@example.com trust quit
```

`gpg` also writes a revocation certificate for each new key into
`~/.gnupg/openpgp-revocs.d`. Keep a copy of that file with the backup. If you
lose the private key, the certificate lets you tell other persons that the key
is not valid.

## Problems

### The passphrase dialog does not show

`gpg-agent` keeps a passphrase in memory for some minutes, thus a second
command usually does not ask again. This is correct.

If a command stops and no dialog shows, look for the dialog behind the other
windows. If there is no dialog, stop the agent. `gpg` starts a new agent with
the next command:

```bash
gpgconf --kill gpg-agent
```

### `gpg: signing failed: No secret key`

`gpg` does not have a private key for the name or the fingerprint that you
gave. List the private keys and compare:

```bash
gpg --list-secret-keys --keyid-format long
```

For Git, make sure that `user.signingkey` contains one of these fingerprints:

```bash
git config --show-origin user.signingkey
```

### `WARNING: unsafe permissions on homedir`

Only your user can have access to `~/.gnupg`. Set the permissions again:

```bash
chmod 700 ~/.gnupg
```

### The settings and the paths that `gpg` uses

```console
$ gpgconf --list-dirs homedir agent-socket
/Users/alice/.gnupg
/Users/alice/.gnupg/S.gpg-agent
```
