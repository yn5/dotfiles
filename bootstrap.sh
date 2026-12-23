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

# Check if Homebrew is installed, install if not
install_homebrew() {
    if ! command -v brew &> /dev/null; then
        print_status "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        echo >> /Users/yn5/.zprofile
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> /Users/yn5/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    else
        print_status "Homebrew already installed"
    fi
}

# Install dependencies using Homebrew
install_dependencies() {
    print_status "Installing dependencies..."
    
    brew update

    # Install all required applications
    brew install git
    brew install neovim
    brew install nvm
    brew install uv
    brew install tmux
    brew install zsh
    brew install tree
    brew install diff-so-fancy
    brew install gh # git/config.symlink uses it to sign in to GitHub
    brew install bun
    brew install cocoapods
    brew install gitleaks
    brew install xcodegen
    brew install xcbeautify
    brew install xcode-build-server
    brew install swiftlint
    brew install hashicorp/tap/terraform
    brew install googleworkspace-cli
    brew install poppler # PDF tools, Claude Code reads PDF pages with them
    brew install --cask docker-desktop
    brew install --cask ghostty
    brew install --cask visual-studio-code
    brew install --cask claude-code
    brew install --cask anomaly-spaceman # not "spaceman", an unrelated menu bar app

    # Everyday apps
    brew install --cask beeper
    brew install --cask bruno
    brew install --cask claude
    brew install --cask figma
    brew install --cask gcloud-cli
    brew install --cask google-chrome
    brew install --cask google-drive
    brew install --cask granola
    brew install --cask keepingyouawake
    brew install --cask loom
    brew install --cask maccy
    brew install --cask notion
    brew install --cask notion-calendar
    brew install --cask obsidian
    brew install --cask readdle-spark
    brew install --cask sf-symbols
    brew install --cask slack
    brew install --cask sonos
    brew install --cask spotify
    brew install --cask stats
    brew install --cask supercollider
    brew install --cask wispr-flow
    brew install --cask zen
    brew install --cask zoom
    
    # Install Dark Notify (for automatic dark mode in tmux and neovim)
    brew install cormacrelf/tap/dark-notify

    # Install Oh My Zsh
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    fi
    
}

# Create necessary directories
create_directories() {
    print_status "Creating config directories..."
    
    mkdir -p ~/.config/ghostty
    mkdir -p ~/.config/git
    mkdir -p ~/.config/sol
    mkdir -p ~/.config/tmux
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
    
    # Neovim
    ln -sfn ~/.dotfiles/nvim.symlink ~/.config/nvim

    # Sol
    ln -sf ~/.dotfiles/sol/config.json.symlink ~/.config/sol/config.json

    # Spaceman
    ln -sf ~/.dotfiles/spaceman/config.toml.symlink "$HOME/Library/Application Support/Spaceman/config.toml"

    # Tmux
    ln -sf ~/.dotfiles/tmux/tmux.conf.symlink ~/.config/tmux/tmux.conf
    
    # VS Code
    ln -sf ~/.dotfiles/vscode/settings.json.symlink "$HOME/Library/Application Support/Code/User/settings.json"
    ln -sf ~/.dotfiles/vscode/keybindings.json.symlink "$HOME/Library/Application Support/Code/User/keybindings.json"
    
    # Zsh
    ln -sf ~/.dotfiles/zsh/zshrc.symlink ~/.zshrc
}

# Build and install the Sol fork. Skips itself with instructions when Xcode isn't ready.
install_sol() {
    print_status "Installing Sol..."
    ~/.dotfiles/sol/install.sh
}

# Install VS Code extensions
install_vscode_extensions() {
    print_status "Installing VS Code extensions..."

    if ! command -v code &> /dev/null; then
        print_error "VS Code CLI not found, skipping extensions"
        return
    fi

    while IFS= read -r extension; do
        code --install-extension "$extension" --force
    done < ~/.dotfiles/vscode/extensions.txt
}

# Set configuration paramters
configure() {
  # Enable key repeat of the symbol menu. Requires logout and login to take effect.
  defaults write -g ApplePressAndHoldEnabled -bool false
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
    install_dependencies
    create_directories
    create_symlinks
    install_vscode_extensions
    configure
    install_sol # last: it takes long, and its settings must be linked first
    
    print_status "Bootstrap complete! Please restart your terminal."
}

# Run the script
main
