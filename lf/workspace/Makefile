# Needs: lfc, cmake, libpq headers, pgpm, pnpm, and a Postgres reachable through the PG* variables.
DB ?= ____repoName____
export PGDATABASE = $(DB)

LF_SCHEMA = extensions/@pgpm/lf-postgres

.PHONY: setup db build run reset check verify test

# Once after scaffolding: JS dependencies, the event-log schema, and the reactor that writes to it.
setup: lf-packages/lf-postgres $(LF_SCHEMA)
	pnpm install

# Only when missing, so a committed extensions/ stays at the version you pinned.
$(LF_SCHEMA):
	cd packages/checks && pgpm install @pgpm/lf-postgres

lf-packages/lf-postgres:
	git clone --depth 1 https://github.com/constructive-io/lf-postgres.git $@

db:
	createdb $(DB) 2>/dev/null || true
	pgpm deploy --database $(DB) --package checks --yes

build: lf-packages/lf-postgres
	lfc src/Main.lf

run:
	./bin/Main

reset:
	psql -qc "DELETE FROM lf.events WHERE federation = 'main'"

# Fails unless the run logged events and the replicas agree at every tag.
check:
	@psql -c "SELECT * FROM checks.disagreements WHERE federation = 'main'"
	@test "$$(psql -Atc "SELECT count(*) > 0 FROM lf.events WHERE federation = 'main'")" = t
	@test -z "$$(psql -Atc "SELECT 1 FROM checks.disagreements WHERE federation = 'main'")"

# The claims the federation makes, each checked against the log of a real run.
verify:
	bash scripts/verify.sh

test:
	pnpm -r test
