#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Print with color
print_status() {
    echo -e "${GREEN}==>${NC} $1"
}

print_error() {
    echo -e "${RED}==>${NC} $1"
}

# What didn't work, listed at the end so it doesn't scroll by unseen
FAILED=()

# Run a command, and remember it when it fails
try() {
    "$@" || FAILED+=("$*")
}

# Check if Homebrew is installed, install if not
install_homebrew() {
    if [ ! -x /opt/homebrew/bin/brew ]; then
        print_status "Installing Homebrew (asks for your password first)..."
        sudo -v
        NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    else
        print_status "Homebrew already installed"
    fi

    if [ ! -x /opt/homebrew/bin/brew ]; then
        print_error "Installing Homebrew failed, see above. Fix that and run this script again."
        exit 1
    fi

    # Homebrew on the PATH: now, and in every new terminal
    eval "$(/opt/homebrew/bin/brew shellenv)"
    if ! grep -qs 'brew shellenv' ~/.zprofile; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
    fi
}

# Installing Homebrew also installs the Command Line Tools and points macOS to them. Sol needs Xcode.
select_xcode() {
    if [ -d /Applications/Xcode.app ] && [[ "$(xcode-select -p 2> /dev/null)" != /Applications/Xcode.app/* ]]; then
        print_status "Pointing macOS to Xcode..."
        try sudo xcode-select -s /Applications/Xcode.app
    fi
}

# Install dependencies using Homebrew. Only what is used often.
install_dependencies() {
    print_status "Installing dependencies..."

    # Don't ask y/n for every package that brings others along
    export HOMEBREW_NO_ASK=1

    try brew update

    # First, because signing in to everything else needs it
    try brew install --cask 1password

    # These need your password. Every brew command asks for it again, so install them in one.
    print_status "Installing the apps that need your password. It asks once they are downloaded."
    try brew install --cask docker-desktop google-drive nordvpn zoom

    # Tools
    try brew install git
    try brew install nvm
    try brew install uv
    try brew install zsh
    try brew install tree
    try brew install diff-so-fancy
    try brew install gh # git/config.symlink uses it to sign in to GitHub
    try brew install bun
    try brew install cocoapods
    try brew install gitleaks
    try brew install xcodegen
    try brew install xcbeautify
    try brew install xcode-build-server
    try brew install swiftlint
    try brew install googleworkspace-cli
    try brew install hashicorp/tap/terraform # Homebrew's own terraform is an old version
    try brew install rclone
    try brew install poppler # PDF tools, Claude Code reads PDF pages with them
    try brew install --cask ghostty
    try brew install --cask visual-studio-code
    try brew install --cask claude-code
    try brew install --cask anomaly-spaceman # not "spaceman", an unrelated menu bar app

    # Everyday apps
    try brew install --cask beeper
    try brew install --cask claude
    try brew install --cask figma
    try brew install --cask gcloud-cli
    try brew install --cask google-chrome
    try brew install --cask granola
    try brew install --cask keepingyouawake
    try brew install --cask maccy
    try brew install --cask notion
    try brew install --cask notion-calendar
    try brew install --cask obsidian
    try brew install --cask readdle-spark
    try brew install --cask slack
    try brew install --cask spotify
    try brew install --cask stats
    try brew install --cask zen

    # Install Oh My Zsh. Unattended, or it opens a new shell and this script waits until you leave it.
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
        [ -d "$HOME/.oh-my-zsh" ] || FAILED+=("Oh My Zsh")
    fi
}

# Install Node through nvm
install_node() {
    print_status "Installing Node..."

    export NVM_DIR="$HOME/.nvm"
    mkdir -p "$NVM_DIR"
    if [ ! -s /opt/homebrew/opt/nvm/nvm.sh ]; then
        FAILED+=("Node (nvm is missing)")
        return
    fi
    . /opt/homebrew/opt/nvm/nvm.sh --no-use
    if [ "$(nvm version default)" = "N/A" ]; then
        try nvm install --lts
        try nvm alias default 'lts/*'
    fi
    nvm use default > /dev/null
}

# Create necessary directories
create_directories() {
    print_status "Creating config directories..."
    
    mkdir -p ~/.config/ghostty
    mkdir -p ~/.config/git
    mkdir -p ~/.config/sol
    mkdir -p "$HOME/Library/Application Support/Code/User"
    mkdir -p "$HOME/Library/Application Support/Spaceman"
}

# Create symlinks
create_symlinks() {
    print_status "Creating symlinks..."
    
    # Ghostty
    ln -sf ~/.dotfiles/ghostty/config.symlink ~/.config/ghostty/config
    
    # Git
    ln -sf ~/.dotfiles/git/config.symlink ~/.config/git/config
    ln -sf ~/.dotfiles/git/ignore.symlink ~/.config/git/ignore
    
    # Sol
    ln -sf ~/.dotfiles/sol/config.json.symlink ~/.config/sol/config.json

    # Spaceman
    ln -sf ~/.dotfiles/spaceman/config.toml.symlink "$HOME/Library/Application Support/Spaceman/config.toml"

    # VS Code
    ln -sf ~/.dotfiles/vscode/settings.json.symlink "$HOME/Library/Application Support/Code/User/settings.json"
    ln -sf ~/.dotfiles/vscode/keybindings.json.symlink "$HOME/Library/Application Support/Code/User/keybindings.json"
    
    # Zsh
    ln -sf ~/.dotfiles/zsh/zshrc.symlink ~/.zshrc
}

# Build and install the Sol fork. Skips itself with instructions when Xcode isn't ready.
install_sol() {
    print_status "Installing Sol..."
    try ~/.dotfiles/sol/install.sh
}

# Install VS Code extensions
install_vscode_extensions() {
    print_status "Installing VS Code extensions..."

    if ! command -v code &> /dev/null; then
        FAILED+=("VS Code extensions (the code command is missing)")
        return
    fi

    local extension options=()
    while IFS= read -r extension; do
        options+=(--install-extension "$extension")
    done < ~/.dotfiles/vscode/extensions.txt
    code "${options[@]}" --force || FAILED+=("VS Code extensions (see above for which)")
}

# Set macOS settings. Some only take effect after logging out and in.
configure() {
    print_status "Setting macOS settings..."

    # Keyboard: holding a key repeats it instead of showing the symbol menu, and repeats fast
    defaults write -g ApplePressAndHoldEnabled -bool false
    defaults write -g KeyRepeat -int 2
    defaults write -g InitialKeyRepeat -int 15
    defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false

    # Caps Lock is Control. macOS keeps this per keyboard: the built-in one (0 0) and what is connected now.
    # For another keyboard: System Settings > Keyboard > Keyboard Shortcuts > Modifier Keys
    { echo 0x0 0x0; hidutil list --matching '{"PrimaryUsagePage":1,"PrimaryUsage":6}' | grep '^0x'; } | sort -u -k1,2 \
        | while read -r vendor product _; do
            defaults -currentHost write -g "com.apple.keyboard.modifiermapping.$((vendor))-$((product))-0" -array \
                '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771129</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771300</integer></dict>'
        done

    # Trackpad (built-in and Bluetooth): tap to click, and four fingers instead of three to swipe
    # between Spaces, because Spaceman uses three
    for trackpad in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
        defaults write $trackpad Clicking -bool true
        defaults write $trackpad TrackpadThreeFingerHorizSwipeGesture -int 0
        defaults write $trackpad TrackpadFourFingerHorizSwipeGesture -int 2
    done
    defaults -currentHost write -g com.apple.mouse.tapBehavior -int 1

    # Appearance: light or dark by time of day
    defaults write -g AppleInterfaceStyleSwitchesAutomatically -bool true

    # Dock: hide it, keep Spaces in a fixed order, group windows by app in Mission Control
    defaults write com.apple.dock autohide -bool true
    # Only open apps: nothing kept in the Dock, no recently used apps
    defaults write com.apple.dock persistent-apps -array
    defaults write com.apple.dock show-recents -bool false
    defaults write com.apple.dock mru-spaces -bool false
    defaults write com.apple.dock expose-group-apps -bool true
    # Bottom-right corner with cmd held down: display to sleep
    defaults write com.apple.dock wvous-br-corner -int 10
    defaults write com.apple.dock wvous-br-modifier -int 1048576

    # Finder: column view
    defaults write com.apple.finder FXPreferredViewStyle -string clmv

    killall Dock Finder 2> /dev/null
}

# Say what is left to do by hand
report() {
    if [ ${#FAILED[@]} -eq 0 ]; then
        print_status "Bootstrap complete! Log out and in, then continue with the README."
        return
    fi

    print_error "Bootstrap finished, but this didn't work:"
    printf '      %s\n' "${FAILED[@]}"
    print_error "See the messages above. The script is safe to run again."
    exit 1
}

main() {
    # Check if running on MacOS
    if [[ "$OSTYPE" != "darwin"* ]]; then
        print_error "This script is intended for MacOS only"
        exit 1
    fi
    
    # Check if dotfiles are in the correct location
    if [ ! -d "$HOME/.dotfiles" ]; then
        print_error "Please clone the dotfiles repository to ~/.dotfiles first"
        exit 1
    fi
    
    install_homebrew
    select_xcode
    install_dependencies
    install_node
    create_directories
    create_symlinks
    install_vscode_extensions
    configure
    install_sol # last: it takes long, and its settings must be linked first
    report
}

# Run the script
main
