[default]
_default:
  @just --list

required := "pnpm bun"
optional := ""

[private]
_check cmd:
  @command -v {{cmd}} >/dev/null || (>&2 echo "Error: {{cmd}} not found" && exit 1)

# check dependencies
doctor:
  #!/usr/bin/env bash
  required_missing=0

  for cmd in {{required}}; do
    just _check "$cmd" 2>/dev/null
    if [ $? -ne 0 ]; then
      echo "required missing: $cmd"
      required_missing=1
    else
      echo "required present: $cmd"
    fi
  done

  for cmd in {{optional}}; do
    just _check "$cmd" 2>/dev/null
    if [ $? -ne 0 ]; then
      echo "optional missing: $cmd"
    else
      echo "optional present: $cmd"
    fi
  done

  exit $required_missing 

install *packages:
  {{ if packages == "" { "pnpm install" } else { "pnpm install  " + packages } }}

install-dev +packages:
  pnpm add -D {{ packages }}

dev:
  bun run dev

test:
  bun test

# Build for production
build:
  pnpm build

install-font font:
  pnpm install -D @fontsource-variable/{{ font }}

install-unpic:
  pnpm add @unpic/react

install-every-layout-plugin:
  pnpm install -D tailwind-every-layout@latest

init-shadcnui:
  pnpm dlx shadcn@latest init

