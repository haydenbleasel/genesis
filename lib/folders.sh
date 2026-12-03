configure_folders() {
  # ~/repos holds every repo, side by side, including the Home Repo
  # (home-repo) that points at the rest. Conductor and T3 Code keep their
  # own worktrees (~/conductor, ~/.t3).
  mkdir -p "$HOME/repos"
  echo "✓ ~/repos ready"
}
