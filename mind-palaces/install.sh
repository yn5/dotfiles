#!/bin/bash

# Suggests setting up mind palaces: private repos with a Claude Code workspace in them. This repo is
# public, so it doesn't name any. It finds them through your GitHub sign-in: repos you administer
# whose name ends in "mind-palace". Safe to run again, for example when there is a new one.
#
# A palace is suggested with yes as the default when its .claude/palace.env has PALACE_ON_EVERY_MAC=1.
# <name>-mind-palace goes to ~/code/<name>/<name>-mind-palace.

status() { echo -e "\033[0;32m==>\033[0m $1"; }
error() { echo -e "\033[0;31m==>\033[0m $1"; }

if ! gh auth status &> /dev/null; then
    error "Sign in to GitHub first: gh auth login"
    exit 1
fi

# A palace's own install script needs Node, which comes from nvm
if ! command -v node &> /dev/null; then
    export NVM_DIR="$HOME/.nvm"
    [ -s /opt/homebrew/opt/nvm/nvm.sh ] && . /opt/homebrew/opt/nvm/nvm.sh
fi

if ! palaces="$(gh api --paginate 'user/repos?per_page=100' --jq \
    '.[] | select((.name | endswith("mind-palace")) and .permissions.admin and (.archived | not)) | .full_name')"; then
    error "Couldn't list your GitHub repos, see above."
    exit 1
fi
if [ -z "$palaces" ]; then
    status "No mind palaces found."
    exit 0
fi

failed=0
for repo in $palaces; do
    name="${repo#*/}"
    folder="$HOME/code/${name%-mind-palace}/$name"

    if [ -e "$folder" ]; then
        status "$name is already in $folder"
        continue
    fi

    # Yes or no when you just press Enter
    default=n hint="y/N"
    if gh api "repos/$repo/contents/.claude/palace.env" -H "Accept: application/vnd.github.raw+json" 2> /dev/null \
        | grep -q '^PALACE_ON_EVERY_MAC=1'; then
        default=y hint="Y/n"
    fi
    read -r -p "Set up $name in $folder? [$hint] " answer || exit 1
    case "${answer:-$default}" in
        [yY]*) ;;
        *) continue ;;
    esac

    if ! gh repo clone "$repo" "$folder"; then
        error "Cloning $name failed, see above."
        failed=1
        continue
    fi
    if [ -x "$folder/install.sh" ] && ! "$folder/install.sh"; then
        error "$name isn't ready yet. Do what it says above, then run: $folder/install.sh"
        failed=1
    fi
done
exit $failed
