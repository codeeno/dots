#!/usr/bin/env bash
# Kills all sessions, then deletes them, so that new ones start with the current config

# Keep going when it runs in one of the sessions, as killing that closes its terminal
trap "" HUP

# Fails when nothing is running
zellij kill-all-sessions --yes &>/dev/null || true
# Killed sessions take a moment to end. --force does not kill, despite its help text
for _ in {1..50}; do
  if ! zellij list-sessions --no-formatting 2>/dev/null | grep -qv "(EXITED"; then break; fi
  sleep 0.1
done
zellij delete-all-sessions --yes &>/dev/null
