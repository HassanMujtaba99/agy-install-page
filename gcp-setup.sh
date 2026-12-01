#!/usr/bin/env bash
# Sets up a Google Cloud project for Antigravity "Pay As You Go":
#   1. picks (or waits for) a billing account with credits
#   2. creates a new project
#   3. links billing to it
#   4. enables the Gemini Enterprise API (aiplatform.googleapis.com)
# Then prints the project ID to paste into Antigravity.
# Unofficial helper made for an event; not affiliated with Google.
#
# Easiest: run it in Google Cloud Shell (gcloud is already installed and signed in).
# Optional overrides: PROJECT_ID=existing-project BILLING_ACCOUNT=XXXXXX-XXXXXX-XXXXXX bash gcp-setup.sh
set -uo pipefail

API="aiplatform.googleapis.com"
FREE_TRIAL_URL="https://console.cloud.google.com/freetrial"
BILLING_URL="https://console.cloud.google.com/billing"

say()  { printf '\n\033[1m%s\033[0m\n' "$*"; }
fail() { printf '\n\033[31mProblem:\033[0m %s\n' "$*"; exit 1; }
ask()  { local a; read -r -p "$1" a <"${AG_TTY:-/dev/tty}" || true; printf '%s' "$a"; }

command -v gcloud >/dev/null 2>&1 || fail "gcloud isn't installed here. Use the 'Open in Cloud Shell' button on the install page instead; it has gcloud ready."

# --- 1. Account -------------------------------------------------------------
ACCOUNT="$(gcloud config get-value account 2>/dev/null)"
if [ -z "$ACCOUNT" ]; then
  say "Signing in to Google Cloud..."
  gcloud auth login --brief || fail "Sign-in didn't finish. Run the script again."
  ACCOUNT="$(gcloud config get-value account 2>/dev/null)"
fi
say "Signed in as: $ACCOUNT"
echo "Use this same Google account when you sign in to Antigravity."

# --- 2. Billing account (this is where your credits live) ------------------
pick_billing() {
  mapfile -t BAS < <(gcloud billing accounts list --filter="open=true" --format="value(name.basename(),displayName)" 2>/dev/null)
}
BA="${BILLING_ACCOUNT:-}"
if [ -z "$BA" ]; then
  pick_billing
  while [ "${#BAS[@]}" -eq 0 ]; do
    say "You don't have a billing account with credits yet."
    echo "Do ONE of these in a browser tab, then come back here:"
    echo "  - Redeem the event credit code from the organisers (they'll give you the link), or"
    echo "  - Start the Google Cloud free trial: $FREE_TRIAL_URL"
    ask "Press Enter once that's done (or Ctrl+C to stop)... " >/dev/null
    pick_billing
  done
  if [ "${#BAS[@]}" -eq 1 ]; then
    BA="${BAS[0]%%$'\t'*}"
    say "Using billing account: ${BAS[0]#*$'\t'} ($BA)"
  else
    say "You have more than one billing account. Which one has your event credits?"
    for i in "${!BAS[@]}"; do printf '  %d) %s (%s)\n' "$((i+1))" "${BAS[$i]#*$'\t'}" "${BAS[$i]%%$'\t'*}"; done
    while :; do
      n="$(ask "Type a number: ")"
      if [[ "$n" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le "${#BAS[@]}" ]; then BA="${BAS[$((n-1))]%%$'\t'*}"; break; fi
      echo "Please type a number from the list."
    done
  fi
fi

# --- 3. Project -------------------------------------------------------------
PID="${PROJECT_ID:-}"
if [ -z "$PID" ]; then
  PID="agy-$(date +%m%d)-$(tr -dc 'a-z0-9' </dev/urandom 2>/dev/null | head -c 6)"
  say "Creating project $PID ..."
  gcloud projects create "$PID" --name="Antigravity" --quiet \
    || fail "Couldn't create a project. If it mentions Terms of Service, open https://console.cloud.google.com once, accept the terms, and run this again. If it mentions a quota, ask a helper."
else
  say "Using existing project $PID"
fi

# --- 4. Link billing --------------------------------------------------------
say "Linking billing to $PID ..."
if ! gcloud billing projects link "$PID" --billing-account="$BA" --quiet; then
  fail "Couldn't link billing. New accounts can only link a few projects; unlink an old one at $BILLING_URL or ask a helper. Then run: PROJECT_ID=$PID bash gcp-setup.sh"
fi

# --- 5. Enable the API ------------------------------------------------------
say "Turning on the Gemini Enterprise API (takes up to a minute)..."
ok=""
for try in 1 2 3; do
  if gcloud services enable "$API" --project="$PID" --quiet; then ok=1; break; fi
  echo "Not ready yet, retrying in 15 seconds..."; sleep 15
done
[ -n "$ok" ] || fail "Couldn't turn on the API. Run again with: PROJECT_ID=$PID bash gcp-setup.sh"

gcloud config set project "$PID" --quiet >/dev/null 2>&1 || true

# --- Done -------------------------------------------------------------------
cat <<EOF

=====================================================================
  All set. Your project ID is:

      $PID

  Now in the Antigravity app:
    1. Choose "Use Business Account"
       (if you signed in before: "Other sign-in options" first)
    2. "Continue with Google Cloud" and sign in as $ACCOUNT
    3. Billing model: Pay As You Go
    4. Project: $PID
    5. Region: Global
  Then pick Gemini 4 Carbon or Argon in the model menu.
=====================================================================
EOF
