#!/usr/bin/env zsh
# ~/.zsh/tmux-chooser.sh

# If already inside a tmux session, simply drop into a normal shell.
if [[ -n "$TMUX" ]]; then
  exec zsh
fi

# Ensure gum is installed.
if ! command -v gum &> /dev/null; then
  echo "gum is not installed. Please install it from https://github.com/charmbracelet/gum"
  exit 1
fi

# Retrieve list of existing tmux sessions, if any.
sessions=$(tmux ls 2>/dev/null | cut -d: -f1)
typeset -a sess_opts

if [[ -z "$sessions" ]]; then
  # No sessions exist, create and attach to 'default'
  echo "No tmux sessions found. Creating a new session named 'default'."
  tmux new-session -c "$HOME" -s "default"
  exit 0
fi

# If sessions exist, populate the options
while IFS= read -r session; do
  sess_opts+=("$session")
done <<< "$sessions"
sess_opts+=("Create New Session")

# Let the user pick a session using gum's interactive chooser.
choice=$(printf "%s\n" "${sess_opts[@]}" | gum choose --header "Select a tmux session:")

# If the user cancels or doesn't choose anything, exit.
if [[ -z "$choice" ]]; then
  echo "No selection made. Exiting."
  exit 1
fi

if [[ "$choice" == "Create New Session" ]]; then
  # Prompt for a new session name using gum input.
  session_name=$(gum input --placeholder "Enter new session name")
  if [[ -z "$session_name" ]]; then
    echo "No session name provided. Exiting."
    exit 1
  fi
  tmux new-session -c "$HOME" -s "$session_name"
else
  tmux attach-session -t "$choice"
fi
