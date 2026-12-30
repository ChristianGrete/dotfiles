# shellcheck disable=SC2016

unset XDG_CONFIG_HOME

# Usage: __environment_projects OS
# Re-sources environment.sh as OS with $HOME set to the test directory and
# prints PROJECTS, or "unset".
__environment_projects() {
  HOME="$TEST_TMP"
  export DOTFILES_OS="$1"
  . "$DOTFILES/etc/environment.sh"
  printf '%s' "${PROJECTS-unset}"
}

# Usage: __environment_user_dirs LINE...
__environment_user_dirs() {
  mkdir -p '.config'
  printf '%s\n' "$@" > '.config/user-dirs.dirs'
}

test_environment_projects_follows_xdg_on_linux() {
  mkdir 'Workspace' 'Projects'
  __environment_user_dirs '# comment' 'XDG_PROJECTS_DIR="$HOME/Workspace"'

  assert_eq "$(__environment_projects 'linux')" "$TEST_TMP/Workspace"
}

test_environment_projects_accepts_absolute_xdg_paths_on_linux() {
  mkdir -p 'elsewhere/code'
  __environment_user_dirs "XDG_PROJECTS_DIR=\"$TEST_TMP/elsewhere/code/\""

  assert_eq "$(__environment_projects 'linux')" "$TEST_TMP/elsewhere/code"
}

test_environment_projects_honors_xdg_config_home_on_linux() {
  mkdir -p 'Projects' 'custom'
  printf '%s\n' 'XDG_PROJECTS_DIR="$HOME/Projects"' > 'custom/user-dirs.dirs'
  export XDG_CONFIG_HOME="$TEST_TMP/custom"

  assert_eq "$(__environment_projects 'linux')" "$TEST_TMP/Projects"
}

test_environment_projects_treats_home_as_unconfigured_on_linux() {
  __environment_user_dirs 'XDG_PROJECTS_DIR="$HOME/"'

  assert_eq "$(__environment_projects 'linux')" 'unset'
}

test_environment_projects_requires_an_existing_dir_on_linux() {
  __environment_user_dirs 'XDG_PROJECTS_DIR="$HOME/Projects"'

  assert_eq "$(__environment_projects 'linux')" 'unset'
}

test_environment_projects_ignores_projects_without_xdg_on_linux() {
  mkdir 'Projects'

  assert_eq "$(__environment_projects 'linux')" 'unset'
}

test_environment_projects_drops_inherited_values() {
  export PROJECTS='stale'

  assert_eq "$(__environment_projects 'linux')" 'unset'
}

test_environment_projects_uses_home_projects_on_darwin() {
  mkdir 'Workspace' 'Projects'
  __environment_user_dirs 'XDG_PROJECTS_DIR="$HOME/Workspace"'

  assert_eq "$(__environment_projects 'darwin')" "$TEST_TMP/Projects"
}

test_environment_projects_requires_home_projects_on_darwin() {
  assert_eq "$(__environment_projects 'darwin')" 'unset'
}
