# Dotfiles

For MacOS.

## Bootstrapping a new machine

Meant for a fresh install. It installs only what is used often.

### Before the script

1. Install Xcode and Things from the App Store. Xcode is big, so start with it
2. Open Xcode once, and add your Apple account under Settings → Accounts: Sol is built with it
3. Finish setting up Xcode. It comes with `git`; the script installs the Command Line Tools
   ```bash
   sudo xcodebuild -runFirstLaunch
   ```
4. Clone this repo into `~/.dotfiles`. Over https, which needs no sign-in
   ```bash
   git clone https://github.com/yn5/dotfiles.git ~/.dotfiles
   ```

### The script

```bash
~/.dotfiles/bootstrap.sh
```

It asks for your password at the start, and again once Docker, Google Drive, NordVPN and Zoom are
downloaded. After that it needs nothing from you. At the end it lists what didn't work; it is safe to
run again.

### After the script

1. Log out and in, so all macOS settings take effect
2. Sign in to 1Password, then to the other apps
3. Sign in to GitHub. Choose SSH and let it make and upload a new key
   ```bash
   gh auth login
   ```
4. Set up your mind palaces (private Claude Code workspaces). The script finds them through your GitHub
   sign-in and asks about each one. Run it again when there is a new one
   ```bash
   ~/.dotfiles/mind-palaces/install.sh
   ```
5. Turn off Spotlight's `⌘Space` under System Settings → Keyboard → Keyboard Shortcuts → Spotlight:
   Sol uses it
6. Give Sol Accessibility access when macOS asks. The bootstrap script builds it from
   [the fork](https://github.com/weaselandfox/sol#install-this-fork) in `~/code/wslfx/sol` (set `SOL_DIR`
   for another place). If Xcode wasn't ready, it says what to do; then run `~/.dotfiles/sol/install.sh`.
   Don't use Homebrew's `sol`: that is the original and would overwrite the fork
7. Open Spaceman (tiling window manager) and give it Accessibility access. From macOS 27.3 that list is
   called System & App Protection Override
8. Open Ghostty, give it access in the same list, and quit and open it again: without it, the global
   `⌥Space` for the quick terminal does nothing. It opens without a window. Add it under System Settings →
   General → Login Items, because the shortcut only works while Ghostty runs
9. Make Zen the default browser, in its own settings

## Keeping this up to date

- Settings are symlinked, so a change made in an app shows up here as a git diff. Commit it.
- Sol is the exception: when it saves a setting, it replaces the symlink with a plain file. Copy
  `~/.config/sol/config.json` over `sol/config.json.symlink`, then link it again as in `bootstrap.sh`.
- Installed or dropped a tool that belongs on every machine? Update `bootstrap.sh`.
- Changed a macOS setting worth keeping? Add it to `configure` in `bootstrap.sh`.
- Changed VS Code extensions? Run `vscode-extensions-save`.
