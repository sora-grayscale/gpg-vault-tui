#!/usr/bin/env bash
# Source this to get a throwaway demo keyring (Alice + Bob, no passphrases).
# Never touches your real ~/.gnupg.
#
#   source scripts/demo-env.sh
#
# Used by docs/demo.tape (VHS) to record docs/demo.gif.

GVT_DEMO_HOME="${GVT_DEMO_HOME:-/tmp/gvt-demo}"
if [ ! -d "$GVT_DEMO_HOME" ]; then
  mkdir -m 700 -p "$GVT_DEMO_HOME"
  for who in "Alice <alice@example.com>" "Bob <bob@example.com>"; do
    GNUPGHOME="$GVT_DEMO_HOME" gpg --batch --pinentry-mode loopback --passphrase '' \
      --quick-gen-key "$who" ed25519 cert,sign 1y 2>/dev/null
    fpr=$(GNUPGHOME="$GVT_DEMO_HOME" gpg --with-colons --list-keys "$who" | awk -F: '/^fpr/{print $10; exit}')
    GNUPGHOME="$GVT_DEMO_HOME" gpg --batch --pinentry-mode loopback --passphrase '' \
      --quick-add-key "$fpr" cv25519 encr 1y 2>/dev/null
  done
fi
export GNUPGHOME="$GVT_DEMO_HOME"
# No GUI pinentry / clipboard detection inside the recording.
unset DISPLAY WAYLAND_DISPLAY
