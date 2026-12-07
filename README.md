# lf-boilerplates

[pgpm](https://www.npmjs.com/package/pgpm) templates for
[Lingua Franca](https://lf-lang.org) projects that log to Postgres.

```sh
npm install -g pgpm
pgpm init workspace --repo constructive-io/lf-boilerplates
cd my-project
make setup db build verify
```

That gives you a Lingua Franca federation that compiles with `lfc`, logs every event to
Postgres at its logical tag through
[`lf-postgres`](https://github.com/constructive-io/lf-postgres), and checks the run in SQL:

```
ok 1 - consistent: 22 events, replicas agree at every tag
ok 2 - deterministic: second run reproduced the trace
ok 3 - replay: re-running over the existing log wrote nothing new
```

plus a GitHub Actions workflow that does the same on every push.

The project also comes with three agent skills installed under `.agents/skills/`, so an AI
coding agent knows the tooling from the first prompt: `lf-postgres` (the entry point:
logging a federation, checking it in SQL, and which skill to use for the rest), `pgpm`
(migrations) and `constructive-testing` (database tests with
[pgsql-test](https://www.npmjs.com/package/pgsql-test)).

You need [`lfc`](https://www.lf-lang.org/docs/installation) 0.13+, CMake, libpq headers,
`pnpm` 11+ and a Postgres (`pgpm docker start` starts one).

## Related

- [lf-postgres](https://github.com/constructive-io/lf-postgres): the event log these
  templates use, with worked examples (bank, power grid with `maxwait`, bounded
  unavailability) to copy from.
- [`@pgpm/lf-postgres`](https://www.npmjs.com/package/@pgpm/lf-postgres): its schema on npm,
  installed for you by `make setup`.

## Templates

| Template | What it creates |
| --- | --- |
| `lf/workspace` | The project above: `src/Main.lf`, a pgpm module for your checks, tests, Makefile, CI |

Further pgpm modules inside the project come from the standard templates: `pgpm init`.

## How this repository is tested

`.github/workflows/scaffold.yml` scaffolds a project from the branch under test, then
compiles and runs its federation against Postgres and runs its tests and audit, on every
pull request and daily.
