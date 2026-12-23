# Dotfiles

For MacOS.

## Bootstrapping a new machine

1. Run `git` in a terminal window so MacOS will prompt with an option to install it
2. Clone this repo into `~/.dotfiles`
3. Install Xcode and Things from the App Store. Open Xcode once and add your Apple account under
   Settings → Accounts: Sol is built with it
4. Run the bootstrap script
   ```bash
   ~/.dotfiles/bootstrap.sh
   ```
5. Logout and login to make the change of `ApplePressAndHoldEnabled` take effect
6. Give Sol Accessibility access when macOS asks. The bootstrap script builds it from
   [the fork](https://github.com/weaselandfox/sol#install-this-fork) in `~/code/wslfx/sol` (set `SOL_DIR`
   for another place). If Xcode wasn't ready, it says what to do; then run `~/.dotfiles/sol/install.sh`.
   Don't use Homebrew's `sol`: that is the original and would overwrite the fork
7. Open Spaceman (tiling window manager) and give it Accessibility access

## Keeping this up to date

- Settings are symlinked, so a change made in an app shows up here as a git diff. Commit it.
- Sol is the exception: when it saves a setting, it replaces the symlink with a plain file. Copy
  `~/.config/sol/config.json` over `sol/config.json.symlink`, then link it again as in `bootstrap.sh`.
- Installed or dropped a tool that belongs on every machine? Update `bootstrap.sh`.
- Changed VS Code extensions? Run `vscode-extensions-save`.

## Troubleshooting

### Tmux colors
If the theme colors aren't applied after first running the bootstrap script you can try pressing `prefix` + I (capital i, as in Install) to fetch the plugin. Or try running the script in ` ~/.tmux/plugins/tpm/bin/install_plugins`.