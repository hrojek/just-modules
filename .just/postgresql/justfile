set export

# defaults from env
DB_USER := env_var_or_default("DB_USER", "db_user")
DB_NAME := env_var_or_default("DB_NAME", "db_name")
DB_HOST := env_var_or_default("DB_HOST", "db_host")
DB_PORT := env_var_or_default("DB_PORT", "5432")
DB_URL  := env_var_or_default("DB_URL", "postgres://${DB_USER}@${DB_HOST}:${DB_PORT}/${DB_NAME}?sslmode=disable")
DB_PGDATA := env_var_or_default("DB_PGDATA", "db/pgdata")

[default]
_default:
  @just --list

required := "lazysql liquibase psql"
optional := "docker nix postgres"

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

# open SQL client
client: (_check "lazysql")
  lazysql "${DB_URL}"

# remove PostgreSQL local data directory
reset:
  rm -rf ./${DB_PGDATA}

# run PostgreSQL locally
local-run: (_check "initdb") (_check "postgres")
    @if [ ! -d ./${DB_PGDATA} ]; then \
        initdb -D ${DB_PGDATA}; \
    fi
    postgres -h {{DB_HOST}} -p {{DB_PORT}} -D ./${DB_PGDATA}

# initialize the database
init: (_check "psql") (_check "liquibase")
  #!/usr/bin/env bash
  @until pg_isready -h ${dbHost} -p ${dbPort} -U postgres; do sleep 1; done
  createuser -h ${DB_HOST} -p ${DB_PORT} --echo --superuser postgres || true
  createuser -h ${DB_HOST} -p ${DB_PORT} --echo --createdb ${DB_USER} || true
  >&2 echo "Running db/init.sql..."
  psql -h ${DB_HOST} -p ${DB_PORT} -U postgres -d postgres -f db/init.sql
  cd db/
  liquibase update


container-run: (_check "docker")
  docker run --rm \
    --name ${DB_NAME}-postgres \
    -p ${DB_PORT:-5432}:5432 \
    -e POSTGRES_USER=${DB_USER} \
    -e POSTGRES_DB=${DB_NAME} \
    -v $(pwd)${DB_PGDATA}:/var/lib/postgresql/data \
    -d postgres:16

# stop container
container-stop: (_check "docker")
    docker stop ${DB_NAME}-postgres || true

# logs (optional)
container-logs: (_check "docker")
    docker logs -f ${DB_NAME}-postgres



