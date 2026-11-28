set dotenv-load := true

# set export := true

import? 'local.just'

[default]
_default:
  @just --summary \
    | tr ' ' '\n' \
    | grep -v '^_' \
    | awk -F'::' 'NF==1 { print; next } { if ($1 != mod) { if (mod) print ""; mod = $1; print mod } print "  " $2 }'

# Onboards other projects from an external just-modules clone
onboard target:
  #!/usr/bin/env bash
  set -euo pipefail
  if [[ -e {{target}}/justfile || -e {{target}}/.just ]]; then
    >&2 echo "{{target}}/justfile or {{target}}/.just already exist. Skipping."
    exit 0
  fi
  relative_justfile=$(realpath --relative-to="{{target}}" ./justfile)
  relative_justdir=$(realpath --relative-to="{{target}}" ./.just)
  ln -s "${relative_justfile}" {{target}}/justfile
  ln -s "${relative_justdir}" {{target}}/.just
  >&2 echo "Execute cd {{target}} && just bootstrap"

# Initializes the just-modules suite for the current directory
bootstrap:
  @if [ -f local.just ]; then \
    >&2 echo "local.just already exists. Skipping."; \
  else \
    >&2 echo "Creating local.just (modules are opt-in; uncomment as needed)"; \
    { \
      echo "# local.just"; \
      echo "# Uncomment modules to enable them"; \
      echo ""; \
      echo "set export := true"; \
      echo ""; \
      for f in .just/mod-*.just; do \
        [ -e "$f" ] || continue; \
        mod=$(basename "$f" | sed 's/^mod-//; s/\.just$//'); \
        echo "# $mod:"; \
        echo "# import '$f'"; \
        defaults=".just/$mod/defaults.tmpl"; \
        if [ -f "$defaults" ]; then \
          echo "# defaults:"; \
          sed 's/^/# /' "$defaults"; \
        fi; \
        echo ""; \
      done; \
    } > local.just; \
  fi
