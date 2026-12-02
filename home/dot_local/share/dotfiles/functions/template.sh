# Parameter: the name of the file in the dotfiles repo checkout's templates/ folder (templates are repo-only, read via DOTFILE_REPO_PATH)
template() {
  cp $DOTFILE_REPO_PATH/templates/$1 ./$1
  # Rename as appropriate
  if [ $1 = "gitignore" ]; then
    mv gitignore .gitignore
  elif [ $1 = "README" ]; then
    mv README README.md
  elif [ $1 = "env" ]; then
    mv env .env.local
  fi
}
