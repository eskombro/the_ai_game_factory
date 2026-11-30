#!/usr/bin/env bash
# Cron entrypoint for the autonomous game-generation run.
# Runs Claude Code headlessly against a *dedicated* checkout of this repo
# (kept separate from the checkout the deploy workflow serves the live site
# from, to avoid the two processes touching the same working tree).
#
# Fires DAILY, not weekly: scripts/weekly_prompt.md only actually builds a new
# game roughly once a week (it self-gates on "was a game already added in the
# last 7 days?") and otherwise exits almost immediately. The daily cadence
# exists so that if a run gets killed mid-pipeline (e.g. a usage limit), the
# very next day's firing detects the in-progress branch and resumes it from
# its last checkpoint instead of leaving it stalled for days.
#
# Expected to be invoked from cron as:
#   0 6 * * * /path/to/this-checkout/scripts/weekly_autonomous_run.sh >> /path/to/logs/weekly_run.log 2>&1
set -euo pipefail

# cron runs with a minimal PATH and doesn't source ~/.bashrc, so neither
# nvm-managed node/npm/claude nor manually-installed binaries (e.g. gh in
# ~/bin) are found by default. Load both explicitly.
export PATH="$HOME/bin:$HOME/.npm-global/bin:/usr/local/bin:$PATH"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm use default > /dev/null

# Authenticate headless claude with a long-lived subscription token (from
# `claude setup-token`) instead of the interactive OAuth login, whose refresh
# periodically expires and silently breaks every daily run until someone logs
# in again. Kept outside the repo so it can never be committed. Unset any API
# key so runs bill against the subscription, never API credits.
CLAUDE_TOKEN_FILE="$HOME/.config/the_ai_game_factory/claude_oauth_token"
if [ -s "$CLAUDE_TOKEN_FILE" ]; then
  export CLAUDE_CODE_OAUTH_TOKEN="$(< "$CLAUDE_TOKEN_FILE")"
fi
unset ANTHROPIC_API_KEY

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

# Fine-grained pipeline progress checkpoints, written directly to disk by
# game-producer (and the top-level run) as each stage starts/finishes.
# Deliberately kept OUTSIDE the repo (a sibling of REPO_DIR) so it can never
# get picked up by the pipeline's own `git add`/commit step. This is separate
# from stdout/weekly_run.log because nested Agent-tool calls (game-producer,
# and its own subagents) don't stream their internal progress back to this
# script's stdout in real time -- only their final result does, once they
# return. If a run gets killed mid-pipeline (e.g. hitting a usage limit),
# this file is what tells you how far it actually got.
export PIPELINE_LOG="$(dirname "$REPO_DIR")/pipeline_checkpoints.log"

# Failure alerting. Without it a failed run just stops (set -e) and the only
# trace is the log, which once let an expired login break a week of runs
# unnoticed. On any failure, open a GitHub issue (or comment on the one already
# open) so GitHub notifies the repo owner; the next successful run closes it.
# A usage-limit stop only alerts when it repeats on consecutive runs, since the
# next day's firing normally resumes it. The repo is public: only the failing
# command and the tail of claude's output go into the issue.
ALERT_REPO="eskombro/the_ai_game_factory"
ALERT_LABEL="cron-failure"
ALERT_TITLE="Daily autonomous run is failing"
ALERT_STATE="$(dirname "$REPO_DIR")/cron_alert_state"  # consecutive usage-limit stops
RUN_OUT="$(mktemp)"
STEP="setup"  # the step running when the script exits, named in the alert

on_exit() {
  local status=$1 issue limit_runs body
  trap - EXIT
  set +e
  issue="$(gh issue list --repo "$ALERT_REPO" --label "$ALERT_LABEL" --state open \
    --json number -q '.[0].number // empty')"

  if [ "$status" -eq 0 ]; then
    rm -f "$ALERT_STATE"
    [ -n "$issue" ] && gh issue close "$issue" --repo "$ALERT_REPO" \
      --comment "Recovered: run at $(date -u +%Y-%m-%dT%H:%M:%SZ) succeeded."
  else
    if grep -qiE "hit your .*limit" "$RUN_OUT"; then
      limit_runs=$(( $(cat "$ALERT_STATE" 2>/dev/null || echo 0) + 1 ))
      echo "$limit_runs" > "$ALERT_STATE"
    else
      limit_runs=0
      rm -f "$ALERT_STATE"
    fi

    if [ "$limit_runs" -eq 1 ]; then
      echo "Usage limit hit; not alerting unless it repeats on the next run."
    else
      body="$(printf 'Run at %s exited with status %s.\n\nFailed step: `%s`\n\nLast output:\n```\n%s\n```\n\nFull log: `weekly_run.log` on the VPS.' \
        "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$status" "$STEP" "$(tail -n 20 "$RUN_OUT")")"
      if [ -n "$issue" ]; then
        gh issue comment "$issue" --repo "$ALERT_REPO" --body "$body"
      else
        gh issue create --repo "$ALERT_REPO" --label "$ALERT_LABEL" \
          --title "$ALERT_TITLE" --body "$body"
      fi || echo "Failed to send failure alert."
    fi
  fi

  rm -f "$RUN_OUT"
  exit "$status"
}
trap 'on_exit $?' EXIT

echo "===== weekly_autonomous_run.sh starting at $(date -u +%Y-%m-%dT%H:%M:%SZ) =====" | tee -a "$PIPELINE_LOG"

STEP="git checkout main"
git checkout main
STEP="git pull origin main"
git pull origin main

STEP="claude"
claude -p "$(cat scripts/weekly_prompt.md)" --dangerously-skip-permissions --verbose 2>&1 | tee "$RUN_OUT"
STEP="finish"

echo "===== weekly_autonomous_run.sh finished at $(date -u +%Y-%m-%dT%H:%M:%SZ) =====" | tee -a "$PIPELINE_LOG"
