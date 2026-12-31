# ArmorText Homebrew Tap

This is the official [Homebrew](https://brew.sh/) tap for **ArmorText**. It provides a streamlined way to install and manage the ArmorText Desktop Client on macOS via the command line.

> [!NOTE]
> You are reading the `dev/universal` branch: ArmorText **3.0.0**, a single universal dmg that runs on Intel and Apple Silicon, from the production downloads. `dev/` carries our internal track, from the production downloads.

---

## How do I use these?

To install the ArmorText Desktop Client directly, run:

```bash
brew install armortext/tap/armortext-desktop
```

Alternatively, you can add the tap to your local Homebrew installation to make updates more seamless:

```bash
brew tap armortext/tap
brew trust armortext/tap
brew install armortext-desktop
```

A new tap follows the default branch. To follow `dev/universal` instead, see [Release tracks](#release-tracks).

## Available Build Flavors

We provide multiple builds of the desktop client to support different use cases.

| Build Flavor | Installation Command | Description |
| :--- | :--- | :--- |
| **Release** | `brew install armortext/tap/armortext-desktop` | The release build (Recommended). |
| **Debug** | `brew install armortext/tap/armortext-desktop-debug` | Build intended for troubleshooting and development. |

> [!IMPORTANT]
> Both versions install to `/Applications/ArmorText.app`. You should only have one flavor installed at a time. To switch flavors, please uninstall the current version first.

```bash
brew uninstall armortext-desktop
brew install --cask armortext/tap/armortext-desktop-debug
```


## Command-line client

The `armortext` command (CLI and MCP server, for agents and scripts) is a formula:

```bash
brew install armortext/tap/armortext-cli
```

It installs the npm package `@armortext/client-cli` from the development downloads and needs Node, which Homebrew brings. The same package is on our internal npm registry for Yarn installs.

---

## Release tracks

Each branch of this tap is a track and a build. The track says which releases it carries:

| Track | Carries |
| :--- | :--- |
| `ga/` | Public releases, normally the version we recommend running in production. |
| `ea/` | Releases for early adopters, ahead of the public release. |
| `dev/` | Our internal track, from the production downloads. |

The build says what you download:

| Build | Downloads |
| :--- | :--- |
| `multi-arch` | One dmg per architecture, intel and apple silicon. |
| `universal` | A single universal dmg that runs on intel and apple silicon. |

So there are six branches: `ga/multi-arch`, `ga/universal`, `ea/multi-arch`, `ea/universal`, `dev/multi-arch` and `dev/universal`.

### Following a track

Homebrew updates a tap from the branch that the tap's `origin/HEAD` points to. To follow `dev/universal`, first fetch the tap's branches, because `brew update` fetches only the one it follows:

```bash
git -C "$(brew --repository armortext/tap)" fetch origin
```

Then point the tap at the branch:

```bash
git -C "$(brew --repository armortext/tap)" remote set-head origin dev/universal
```

Then check the branch out. If you have ever run a Homebrew developer command, `brew update` returns the tap to the branch it was on, so the casks would not change without this:

```bash
git -C "$(brew --repository armortext/tap)" checkout dev/universal
```

Then update and upgrade as usual:

```bash
brew update
```

```bash
brew upgrade armortext-desktop
```

#### New builds with the same version

On the `dev/` branches, the cask's version ends with the build number, for example `3.0.0,152`, so Homebrew sees each new build. Pin the app if a regular `brew upgrade` should leave it alone:

```bash
brew pin --cask armortext-desktop
```

Check for a new build. A pull in the tap is faster than `brew update` and works in every Homebrew mode:

```bash
(cd "$(brew --repository armortext/tap)" && git pull --ff-only --quiet && HOMEBREW_NO_AUTO_UPDATE=1 brew outdated --cask --verbose armortext-desktop)
```

Upgrade the pinned app:

```bash
(brew unpin --cask armortext-desktop; HOMEBREW_NO_AUTO_UPDATE=1 brew upgrade --cask armortext-desktop; brew pin --cask armortext-desktop)
```

For the debug build, use `armortext-desktop-debug` in these commands.

Use any of the six branch names in place of `dev/universal`, in both the `set-head` and the `checkout`. To go back to the tap's default branch, `main`, point the tap at it and check it out the same way:

```bash
git -C "$(brew --repository armortext/tap)" remote set-head origin --auto
```

```bash
git -C "$(brew --repository armortext/tap)" checkout main
```

> [!WARNING]
> `brew upgrade` installs whatever version the followed branch carries, older or newer. Moving from a `dev/` branch to an `ea/` or `ga/` branch can replace the app with an earlier version.

---

## Maintenance and Updates

To ensure you are running the latest version on this branch (currently **3.0.0**):

```bash
brew update
brew upgrade armortext-desktop
```

### Legacy builds
The previous Intel-only casks (0.35.15) are kept on the `legacy` branch of this tap. It gets no new versions. To follow it, fetch, point the tap at it and check it out as described in [Following a track](#following-a-track), with `legacy` as the branch name.

## Troubleshooting

### Overwriting Manual Installations
If you previously installed ArmorText by downloading the `.dmg` from our portal, Homebrew may require a "force" install to take over management of the application:

```bash
brew install --cask --force armortext/tap/armortext-desktop
```

### Verification
To check the installed version, installation path, and metadata:

```bash
brew info --cask armortext-desktop
```

To check which branch the tap follows:

```bash
git -C "$(brew --repository armortext/tap)" symbolic-ref --short refs/remotes/origin/HEAD
```

---

## Other Platforms

This tap specifically supports **macOS on Intel and Apple Silicon**. For Windows (64-bit/32-bit) or Linux (64-bit) installers, please visit our official download portal:

👉 [**ArmorText Download Portal**](https://portal.armortext.co/#!/download/desktop)

## Contributing

If you encounter issues with this cask or wish to suggest improvements:

1.  Search for existing [Issues](https://github.com/armortext/homebrew-tap/issues).
2.  If the issue is new, please open a new issue with details about your macOS version.
3.  Pull Requests are welcome. Please ensure that any version updates include the correct `sha256` checksum for the latest `.dmg`.

---

**Note:** This repository is maintained by ArmorText. For security-related inquiries or enterprise support, please contact your account representative or visit the [ArmorText Support Portal](https://portal.armortext.co/).
