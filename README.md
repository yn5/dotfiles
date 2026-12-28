# Dotfiles

For MacOS.

## Bootstrapping a new machine

Meant for a fresh install. It installs only what is used often; the rest is under
[Install when needed](#install-when-needed).

### Before the script

1. Install Xcode and Things from the App Store. Xcode is big, so start with it
2. Open Xcode once, and add your Apple account under Settings → Accounts: Sol is built with it
3. Run `git` in a terminal window so macOS will prompt with an option to install the Command Line Tools
4. Point macOS to Xcode, because step 3 points it to the Command Line Tools
   ```bash
   sudo xcode-select -s /Applications/Xcode.app
   sudo xcodebuild -runFirstLaunch
   ```
5. Clone this repo into `~/.dotfiles`. Over https, which needs no sign-in
   ```bash
   git clone https://github.com/yn5/dotfiles.git ~/.dotfiles
   ```

### The script

```bash
~/.dotfiles/bootstrap.sh
```

It asks for your password a few times, so stay around. At the end it lists what didn't work; it is
safe to run again.

### After the script

1. Log out and in, so all macOS settings take effect
2. Sign in to 1Password, then to the other apps
3. Sign in to GitHub. Choose SSH and let it make and upload a new key
   ```bash
   gh auth login
   ```
4. Turn off Spotlight's `⌘Space` under System Settings → Keyboard → Keyboard Shortcuts → Spotlight:
   Sol uses it
5. Give Sol Accessibility access when macOS asks. The bootstrap script builds it from
   [the fork](https://github.com/weaselandfox/sol#install-this-fork) in `~/code/wslfx/sol` (set `SOL_DIR`
   for another place). If Xcode wasn't ready, it says what to do; then run `~/.dotfiles/sol/install.sh`.
   Don't use Homebrew's `sol`: that is the original and would overwrite the fork
6. Open Spaceman (tiling window manager) and give it Accessibility access. From macOS 27.3 that list is
   called System & App Protection Override
7. Make Zen the default browser, in its own settings

## Install when needed

Used now and then, so not part of the script.

| What | Install |
|------|---------|
| Bruno (API client) | `brew install --cask bruno` |
| Loom (screen recordings) | `brew install --cask loom` |
| SF Symbols (Apple's icons) | `brew install --cask sf-symbols` |
| Sonos | `brew install --cask sonos` |
| SuperCollider (sound programming) | `brew install --cask supercollider` |
| Terraform | `brew install hashicorp/tap/terraform` |
| Wispr Flow (dictation) | `brew install --cask wispr-flow` |

## Keeping this up to date

- Settings are symlinked, so a change made in an app shows up here as a git diff. Commit it.
- Sol is the exception: when it saves a setting, it replaces the symlink with a plain file. Copy
  `~/.config/sol/config.json` over `sol/config.json.symlink`, then link it again as in `bootstrap.sh`.
- Installed or dropped a tool that belongs on every machine? Update `bootstrap.sh`, or the list above
  when it is only used now and then.
- Changed a macOS setting worth keeping? Add it to `configure` in `bootstrap.sh`.
- Changed VS Code extensions? Run `vscode-extensions-save`.

## Troubleshooting

### Tmux colors
If the theme colors aren't applied after first running the bootstrap script you can try pressing `prefix` + I (capital i, as in Install) to fetch the plugin. Or try running the script in ` ~/.tmux/plugins/tpm/bin/install_plugins`.
