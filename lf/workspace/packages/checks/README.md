# checks

<p align="center" width="100%">
  <img height="250" src="https://raw.githubusercontent.com/constructive-io/constructive/refs/heads/main/assets/outline-logo.svg" />
</p>

<p align="center" width="100%">
  <a href="https://github.com/____username____/____repoName____/actions/workflows/ci.yml">
    <img height="20" src="https://github.com/____username____/____repoName____/actions/workflows/ci.yml/badge.svg" />
  </a>
   <a href="https://www.npmjs.com/package/____repoName____-checks"><img height="20" src="https://img.shields.io/github/package-json/v/____username____/____repoName____?filename=packages%2Fchecks%2Fpackage.json"/></a>
</p>

Tables and views over the Lingua Franca event log (`lf.events`, from
[`@pgpm/lf-postgres`](https://www.npmjs.com/package/@pgpm/lf-postgres)).

| Object | Purpose |
| --- | --- |
| `checks.disagreements` | Tags at which two sources in one federation logged different values on the same port, or one of them logged nothing. Empty for a consistent run |

## Developing

This module was generated with `pgpm init`. For a complete guide on creating and testing database modules, see [Creating Your First Module](https://constructive.io/learn/modular-postgres/creating-first-module).

```sh
# Install dependencies
pnpm install

# Run tests
pnpm test

# Run tests in watch mode
pnpm test:watch

# Deploy to a database
pgpm deploy --database your_db --createdb --package checks --yes
```

## Auditing

The workspace audits this module's schema together with every other module in
`packages/`, from the workspace root — there is nothing to configure here:

```sh
# From the workspace root: deploys every module into an ephemeral database and
# scans its catalog (security + performance grades)
pnpm run audit:db
```

The gates and the exposed surface to grade against live in the workspace's
`safegres.config.js`; see the workspace README for the rest.

## Credits

This module is tooling for [Lingua Franca](https://lf-lang.org), which is the work of
Edward A. Lee's group at UC Berkeley and their collaborators in the
[lf-lang](https://github.com/lf-lang) community. The research is theirs; see
[lf-lang.org/research](https://www.lf-lang.org/research/) and the papers listed in
[lf-postgres](https://github.com/constructive-io/lf-postgres#credits).

The Postgres tooling ([pgpm](https://www.npmjs.com/package/pgpm),
[pgsql-test](https://www.npmjs.com/package/pgsql-test)) is by
[Constructive](https://constructive.io). This project is independent and is not affiliated
with or endorsed by UC Berkeley or the Lingua Franca project.

## Disclaimer

AS DESCRIBED IN THE LICENSES, THE SOFTWARE IS PROVIDED "AS IS", AT YOUR OWN RISK, AND WITHOUT WARRANTIES OF ANY KIND.

No developer or entity involved in creating this software will be liable for any claims or damages whatsoever associated with your use, inability to use, or your interaction with other users of the code, including any direct, indirect, incidental, special, exemplary, punitive or consequential damages, or loss of profits, cryptocurrencies, tokens, or anything else of value.
