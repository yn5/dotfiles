#!/bin/bash

# Builds and installs the Sol fork (https://github.com/weaselandfox/sol), which has no downloads.
# bootstrap.sh runs this. It is safe to run again, for example after installing Xcode.

SOL_DIR="${SOL_DIR:-$HOME/code/wslfx/sol}"
SOL_REPO="https://github.com/weaselandfox/sol.git"
SOL_README="https://github.com/weaselandfox/sol#install-this-fork"

status() { echo -e "\033[0;32m==>\033[0m $1"; }

# Say what to do, and how to continue afterwards
stop() {
    echo -e "\033[0;31m==>\033[0m Sol is not installed: $1"
    echo "    Then run: ~/.dotfiles/sol/install.sh"
    echo "    More help: $SOL_README"
    exit 1
}

# Homebrew's sol is the original. Homebrew would overwrite the fork with it.
if brew list --cask sol &> /dev/null; then
    stop "Homebrew has the original. Remove it with: brew uninstall --cask sol (settings stay)"
fi

if [ -d /Applications/Sol.app ] && [ -d "$SOL_DIR/.git" ]; then
    status "Sol already installed (to update it: $SOL_README)"
    exit 0
fi

# Xcode comes from the App Store and needs a signed-in Apple account, so that part is by hand
if ! xcodebuild -version &> /dev/null; then
    stop "it needs Xcode.
    1. Install Xcode from the App Store and open it once
    2. Run: sudo xcode-select -s /Applications/Xcode.app
    3. In Xcode, add your Apple account under Settings > Accounts"
fi
if ! xcodebuild -checkFirstLaunchStatus &> /dev/null; then
    stop "Xcode isn't set up yet. Run: sudo xcodebuild -runFirstLaunch"
fi

# The build needs Node, which comes from nvm
if ! command -v node &> /dev/null; then
    export NVM_DIR="$HOME/.nvm"
    mkdir -p "$NVM_DIR"
    . "$(brew --prefix nvm)/nvm.sh"
    command -v node &> /dev/null || nvm install --lts || stop "installing Node failed, see above."
fi

if [ ! -d "$SOL_DIR/.git" ]; then
    status "Getting Sol into $SOL_DIR..."
    mkdir -p "$(dirname "$SOL_DIR")"
    git clone "$SOL_REPO" "$SOL_DIR" || stop "git clone failed, see above."
fi

status "Building Sol (about 6 GB, the first time takes several minutes)..."
"$SOL_DIR/scripts/worktree-setup.sh" || stop "getting its dependencies failed, see above."
"$SOL_DIR/scripts/install-local.sh" || stop "the build failed, see above.
    If it is about signing: add your Apple account in Xcode (Settings > Accounts). Not the
    maintainer of the fork? Choose your own team first, see step 4 of the link below."

status "Sol installed. Give it Accessibility access when macOS asks."
