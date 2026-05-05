
set dotenv-load := true

import '.just/root.just'

[default]
_default:
  @just --summary \
    | tr ' ' '\n' \
    | grep -v '^_' \
    | awk -F'::' 'NF==1 { print; next } { if ($1 != mod) { if (mod) print ""; mod = $1; print mod } print "  " $2 }'

