#!/usr/bin/env bash
# android-custom-skills installer
#
# Quick install (all skills, user scope):
#   curl -fsSL https://raw.githubusercontent.com/kez-lab/android-custom-skills/main/install.sh | bash
#
# Specific skill:
#   curl -fsSL https://raw.githubusercontent.com/kez-lab/android-custom-skills/main/install.sh | bash -s -- compose-preview
#
# Local clone:
#   ./install.sh                       # install all
#   ./install.sh compose-preview       # install one
#   ./install.sh --list                # list available skills
#   ./install.sh --update              # pull latest, keep symlinks
#   ./install.sh --uninstall           # remove every skill from this repo
#   ./install.sh --uninstall <skill>   # remove a specific skill

set -euo pipefail

REPO_URL="${ANDROID_SKILLS_REPO:-https://github.com/kez-lab/android-custom-skills.git}"
INSTALL_DIR="${ANDROID_SKILLS_DIR:-$HOME/.claude/plugins/android-custom-skills}"
SKILLS_LINK_DIR="$HOME/.claude/skills"

c_green() { printf '\033[32m%s\033[0m' "$1"; }
c_red()   { printf '\033[31m%s\033[0m' "$1"; }
c_dim()   { printf '\033[2m%s\033[0m' "$1"; }

log()  { printf '%s %s\n' "$(c_green '→')" "$1"; }
warn() { printf '%s %s\n' "$(c_red '!')" "$1" >&2; }

usage() {
  cat <<EOF
android-custom-skills installer

Usage:
  install.sh [skill ...]            Install specific skills (or all if none given)
  install.sh --list                 List available skills
  install.sh --update               Pull latest from upstream
  install.sh --uninstall [skill]    Uninstall a specific skill, or all skills from this repo
  install.sh --help

Environment variables:
  ANDROID_SKILLS_REPO   Git URL  (default: $REPO_URL)
  ANDROID_SKILLS_DIR    Clone target  (default: $INSTALL_DIR)

Skills install as symlinks under: $SKILLS_LINK_DIR
EOF
}

ensure_repo() {
  if [ -d "$INSTALL_DIR/.git" ]; then
    log "Updating $(c_dim "$INSTALL_DIR")"
    git -C "$INSTALL_DIR" pull --ff-only --quiet
  else
    log "Cloning $REPO_URL → $(c_dim "$INSTALL_DIR")"
    mkdir -p "$(dirname "$INSTALL_DIR")"
    git clone --depth=1 --quiet "$REPO_URL" "$INSTALL_DIR"
  fi
}

list_skills() {
  if [ ! -d "$INSTALL_DIR/skills" ]; then
    return 0
  fi
  find "$INSTALL_DIR/skills" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort
}

install_skill() {
  local skill="$1"
  local src="$INSTALL_DIR/skills/$skill"
  local dst="$SKILLS_LINK_DIR/$skill"

  if [ ! -d "$src" ]; then
    warn "Skill not found: $skill"
    return 1
  fi

  mkdir -p "$SKILLS_LINK_DIR"

  if [ -L "$dst" ] || [ -e "$dst" ]; then
    rm -rf "$dst"
  fi

  ln -s "$src" "$dst"
  log "Installed: $skill"
}

uninstall_skill() {
  local skill="$1"
  local dst="$SKILLS_LINK_DIR/$skill"
  if [ -L "$dst" ] || [ -e "$dst" ]; then
    rm -rf "$dst"
    log "Uninstalled: $skill"
  else
    warn "Not installed: $skill"
  fi
}

uninstall_all_from_this_repo() {
  if [ ! -d "$SKILLS_LINK_DIR" ]; then
    return 0
  fi
  shopt -s nullglob
  local removed=0
  for link in "$SKILLS_LINK_DIR"/*; do
    if [ -L "$link" ]; then
      local target
      target="$(readlink "$link")"
      if [[ "$target" == "$INSTALL_DIR"/* ]]; then
        rm -f "$link"
        log "Uninstalled: $(basename "$link")"
        removed=$((removed + 1))
      fi
    fi
  done
  if [ "$removed" -eq 0 ]; then
    warn "No skills from $INSTALL_DIR were installed"
  fi
}

main() {
  case "${1:-}" in
    --help|-h)
      usage
      exit 0
      ;;
    --list)
      ensure_repo
      list_skills
      exit 0
      ;;
    --update)
      ensure_repo
      log "Repo updated. Existing symlinks point to the same paths."
      exit 0
      ;;
    --uninstall)
      shift
      if [ "$#" -eq 0 ]; then
        uninstall_all_from_this_repo
      else
        for skill in "$@"; do
          uninstall_skill "$skill"
        done
      fi
      exit 0
      ;;
  esac

  ensure_repo

  if [ "$#" -eq 0 ]; then
    log "Installing all skills"
    local count=0
    while IFS= read -r skill; do
      install_skill "$skill"
      count=$((count + 1))
    done < <(list_skills)
    echo
    log "Done — $count skill(s) → $SKILLS_LINK_DIR"
  else
    for skill in "$@"; do
      install_skill "$skill"
    done
    echo
    log "Done — installed to $SKILLS_LINK_DIR"
  fi
}

main "$@"
