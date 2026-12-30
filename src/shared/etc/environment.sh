# Keep the existing editor setup on hosts without VS Code (e.g., servers).
if command -v 'code' > '/dev/null' 2>&1; then
  VISUAL="$(command -v -- 'code')"
  export VISUAL
  export EDITOR="$VISUAL -w"
fi

export WORKSPACE="$HOME/Workspace"

# PROJECTS follows XDG_PROJECTS_DIR from user-dirs.dirs on Linux and ~/Projects
# on macOS. It stays unset without an existing directory; a value of $HOME
# means unconfigured (xdg-user-dirs falls back to it).
__dotfiles_environment_projects() {
  local file="${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs"
  local line dir=''

  unset PROJECTS

  case "$DOTFILES_OS" in
    linux)
      [[ -r "$file" ]] || return 0

      while IFS= read -r line || [[ -n "$line" ]]; do
        [[ "$line" == 'XDG_PROJECTS_DIR="'*'"' ]] || continue
        dir="${line#XDG_PROJECTS_DIR=\"}"
        dir="${dir%\"}"
        # shellcheck disable=SC2016
        [[ "$dir" == '$HOME' || "$dir" == '$HOME/'* ]] && dir="$HOME${dir#\$HOME}"
      done < "$file"
      ;;
    darwin)
      dir="$HOME/Projects"
      ;;
  esac

  dir="${dir%/}"
  [[ -n "$dir" && "$dir" != "$HOME" && -d "$dir" ]] || return 0

  export PROJECTS="$dir"
}

__dotfiles_environment_projects
unset -f __dotfiles_environment_projects

# Potential extension candidates (tool-specific, non-system-native).
if [[ "$DOTFILES_OS" == 'linux' ]]; then
  export CARGO_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/cargo"
  export RUSTUP_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/rustup"
  [[ -r "$CARGO_HOME/env" ]] && . "$CARGO_HOME/env"
fi
