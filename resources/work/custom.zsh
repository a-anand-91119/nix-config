# Work-only shell customizations: your own aliases and functions.
#
# This file lives outside the Nix repo (~/.config/zsh/work.zsh). Nix creates it
# once from the template resources/work/custom.zsh and then never touches it
# again, so edit it freely. Every new interactive zsh sources it. Apply changes
# to the current terminal with `wreload`; open it with `wedit`.

# --- AWS Session Manager helpers ----------------------------------------------
# Everything below the helpers is a one-liner that calls them. To add a new
# target, copy one of the commands and change the region, instance and so on.

# _ssm_start <args for `aws ssm start-session`>
# Runs the session. Uses the installed session-manager-plugin when it is on
# PATH, otherwise borrows it from Nix for this one command.
_ssm_start() {
  if command -v session-manager-plugin >/dev/null 2>&1; then
    aws ssm start-session "$@"
  else
    nix shell nixpkgs#ssm-session-manager-plugin --command aws ssm start-session "$@"
  fi
}

# _ssm_shell <region> <instance-id> [document-name] [profile]
# Interactive shell on an instance. Leave the document or profile empty ("")
# to use the default.
_ssm_shell() {
  local -a args=(--region "$1" --target "$2")
  [[ -n $3 ]] && args+=(--document-name "$3")
  [[ -n $4 ]] && args+=(--profile "$4")
  _ssm_start "${args[@]}"
}

# _ssm_forward <region> <instance-id> <remote-port> <local-port> [profile]
# Port-forwarding tunnel: localhost:<local-port> -> instance:<remote-port>.
_ssm_forward() {
  local -a args=(
    --region "$1" --target "$2"
    --document-name AWS-StartPortForwardingSession
    --parameters "portNumber=$3,localPortNumber=$4"
  )
  [[ -n $5 ]] && args+=(--profile "$5")
  _ssm_start "${args[@]}"
}

# --- AWS Session Manager commands ---------------------------------------------

# Open an RDP tunnel to the Open Dental host.
#   ssm-open-dental [instance-id] [remote-port] [local-port] [region]
# Then connect your RDP client to localhost:<local-port>.
ssm-open-dental() {
  _ssm_forward "${4:-us-east-2}" "${1:-i-03f2cc1d48678c742}" "${2:-3389}" "${3:-13389}"
}

# Open a tunnel to the OCR host, then connect to localhost:5483.
#   ssm-ocr
ssm-ocr() {
  _ssm_forward us-west-1 i-01356768d4dac0898 5483 5483
}

# Open a shell on the staging diagnostics server.
#   ssm-diagnostics-staging
ssm-diagnostics-staging() {
  _ssm_shell us-west-1 i-0c65713a7023ac408 nt-diagnostics-staging-session admin
}

# Open a shell on the production diagnostics server.
#   ssm-diagnostics-production
ssm-diagnostics-production() {
  _ssm_shell us-east-2 i-0dd8f3e6c7af84c1f nt-diagnostics-production-session admin
}

# --- Other ----------------------------------------------------------------------

# Tailscale CLI bundled with the macOS app.
alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"

# More examples:
# alias k8s-work='kubectl --context work'
# mything() { cd ~/Projects/mything && ./run.sh "$@"; }
