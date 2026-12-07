# ____repoName____

<p align="center" width="100%">
  <img height="250" src="https://raw.githubusercontent.com/constructive-io/constructive/refs/heads/main/assets/outline-logo.svg" />
</p>

<p align="center" width="100%">
  <a href="https://github.com/____username____/____repoName____/actions/workflows/ci.yml">
    <img height="20" src="https://github.com/____username____/____repoName____/actions/workflows/ci.yml/badge.svg" />
  </a>
</p>


A [Lingua Franca](https://lf-lang.org) project with a Postgres event log.

Reactors log what they see to Postgres through
[`lf-postgres`](https://github.com/constructive-io/lf-postgres), keyed by Lingua Franca's
logical tag. What the run should have guaranteed is then a SQL query, kept in a
[pgpm](https://www.npmjs.com/package/pgpm) module and tested with
[pgsql-test](https://www.npmjs.com/package/pgsql-test). Postgres only records;
Lingua Franca still does all the coordination.

## Getting Started

Needs [`lfc`](https://www.lf-lang.org/docs/installation) 0.13+, CMake, libpq headers
(`libpq-dev` on Debian/Ubuntu), `pgpm`, `pnpm` 11+ and a Postgres reachable through the
standard `PG*` variables (`pgpm docker start && eval "$(pgpm env)"` starts one).

```sh
make setup      # once: JS dependencies, the event-log schema from npm, the reactor
make db build   # deploy the schema with pgpm, compile src/Main.lf
make verify     # run the federation; check consistency, determinism and replay in SQL
make test       # schema tests on pgsql-test
```

Commit `extensions/` after `make setup`: it pins the schema version your project deploys.

## What is here

| Path | What it is |
| --- | --- |
| `src/Main.lf` | A source and two replicas as separate federates, each replica logging its running sum. Replace with your own reactors |
| `packages/checks` | pgpm module for your own tables and views over the log. Ships `checks.disagreements`: tags where replicas logged different values, or one logged nothing |
| `scripts/verify.sh` | Runs the federation and asserts on its trace |
| `.github/workflows/ci.yml` | Runs all of the above on every push: `lfc`, the federation, pgsql-test, the schema audit |

To log from a reactor of your own:

```
import PgEventLog from <lf-postgres>

log = new PgEventLog(federation="main", source="r1", port="sum")
my_reactor.out -> log.in
```

Add a check with `cd packages/checks && pgpm add schemas/checks/views/my_check`, then
write its deploy, revert and verify SQL and a test beside the existing one.

### Auditing

[safegres](https://www.npmjs.com/package/safegres) grades the schema this workspace
deploys on two independent axes — security (grants, RLS, policy coverage and behavior)
and performance (predicates no index can serve, per-row function calls, foreign keys
without a covering index). It runs from the workspace root and needs no configuration
per module: every module under `packages/` is deployed into one ephemeral database and
that catalog is scanned, so a module joins the audit the moment `pgpm init` creates it.

```sh
# Audit: deploys every module into an ephemeral database and scans its catalog
pnpm run audit:db

# Accept today's performance findings as debt, so CI gates only on new ones
pnpm run audit:db:baseline

# Audit a database you already have instead
pnpm exec safegres audit --database your_db
```

The gates and the exposed surface to grade against live in `safegres.config.js`;
the run also writes JSON, markdown and SARIF reports to `safegres-reports/`.
`safegres-perf-baseline.json` starts empty and is committed — it is the accepted
performance debt, and the only audit file that carries state. CI runs the same audit
as a single `Database audit (safegres)` job.

Declaring `exposure` in the config is the first thing worth doing: until the audit
knows which schemas and roles your API reaches it has to assume the whole database
is, and caps the score at the `B` the gate allows.

### Using your own PostgreSQL

`pgpm docker start` is a convenience, not a requirement. If PostgreSQL (17+) is already
running on your machine, point pgpm at it and carry on — nothing else changes:

```sh
export PGHOST=localhost PGPORT=5432 PGUSER=postgres PGPASSWORD=yourpassword
pgpm admin-users bootstrap --yes   # once: creates the roles pgpm and tests expect
```

Don't run `eval "$(pgpm env)"` in that case: it prints the Docker container's defaults
(`postgres`/`password` on `localhost:5432`) and would overwrite yours. If you want the
Docker container *alongside* an existing server, give it another port and match it:
`pgpm docker start --port 5433` then `export PGPORT=5433`.

### Install scripts

`pnpm install` never asks you to approve build scripts here: every dependency that
wants to run code at install time already has a decision in `pnpm-policy.yaml`. If a
new dependency stops the install with `ERR_PNPM_IGNORED_BUILDS`, add it there — under
`allowBuilds` with a reason if it truly needs its script, or as `false` if it does not —
and run `pnpm run policy`. Don't use `pnpm approve-builds`; it writes outside the
managed block and `pnpm run policy:check` will fail.

### Working with an AI agent

Three skills are installed under `.agents/skills/`:

| Skill | What it covers |
| --- | --- |
| `lf-postgres` | Start here. Routes each job to the right skill, and covers logging a federation with `PgEventLog` and checking the run in SQL by logical tag |
| `pgpm` | pgpm's commands, the deploy/revert/verify pattern, plan files, dependencies and CI |
| `constructive-testing` | Writing database tests with pgsql-test: isolated databases, seeding, transactions, snapshots |

Agents that read `.agents/skills/` (Codex, Cursor, Gemini CLI, opencode, ...) pick them up
automatically; see [AGENTS.md](./AGENTS.md).

For an agent that looks elsewhere — Claude Code reads `.claude/skills/` — either point it
at the `SKILL.md` files directly, or install the skills into the location it expects:

```sh
npx skills add https://github.com/constructive-io/lf-postgres --skill lf-postgres
```

`lf-postgres` is the entry point: it routes each job to the other two and tells the agent
how to fetch them if they are missing.

### Prerequisites

- Node.js 22+
- pnpm
- Docker, or a local PostgreSQL 17+ you have superuser credentials for
- PostgreSQL client tools (`psql`)
- pgpm (`npm install -g pgpm`)

See [Prerequisites](https://constructive.io/learn/quickstart/prerequisites) for detailed setup instructions.

## Credits

**🛠 Built by the [Constructive](https://constructive.io) team — creators of modular Postgres tooling for secure, composable backends. If you like our work, contribute on [GitHub](https://github.com/constructive-io).**

## Disclaimer

AS DESCRIBED IN THE LICENSES, THE SOFTWARE IS PROVIDED "AS IS", AT YOUR OWN RISK, AND WITHOUT WARRANTIES OF ANY KIND.

No developer or entity involved in creating this software will be liable for any claims or damages whatsoever associated with your use, inability to use, or your interaction with other users of the code, including any direct, indirect, incidental, special, exemplary, punitive or consequential damages, or loss of profits, cryptocurrencies, tokens, or anything else of value.
