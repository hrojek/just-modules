
# defaults from env
IMAGE      := env_var_or_default("IMAGE", "app")
TAG        := env_var_or_default("TAG", "latest")
DOCKERFILE := env_var_or_default("DOCKERFILE", "Dockerfile")
CONTEXT    := env_var_or_default("CONTEXT", ".")

[default]
_default:
  @just --list

required := "docker"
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

build image=IMAGE tag=TAG dockerfile=DOCKERFILE context=CONTEXT:
  docker build -f {{dockerfile}} -t {{IMAGE}}:{{tag}} {{context}}

run image=IMAGE tag=TAG *args:
  docker run {{args}} {{IMAGE}}:{{tag}}
