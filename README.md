<p align="center">
  <a href="https://query.farm">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://query.farm/media-kit/logo/wordmark-dark.svg">
      <img src="https://query.farm/media-kit/logo/wordmark-light.svg" alt="Query.Farm" width="300">
    </picture>
  </a>
</p>

<h1 align="center">vgi-typesafe</h1>

<p align="center">
  <a href="https://github.com/Query-farm/vgi-typesafe/actions/workflows/ci.yml"><img src="https://github.com/Query-farm/vgi-typesafe/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://github.com/Query-farm/vgi-typesafe/releases/latest"><img src="https://img.shields.io/github/v/release/Query-farm/vgi-typesafe?sort=semver&color=45632F" alt="Latest release"></a>
  <a href="https://query.farm/products/orchard/connectors/typesafe/"><img src="https://img.shields.io/badge/docs-Orchard-D9A441" alt="Documentation on Orchard"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="License: MIT"></a>
  <a href="https://query.farm/vgi/"><img src="https://query.farm/media-kit/shields/vgi-worker.svg" alt="vgi worker: query.farm" height="20"></a>
</p>

<p align="center"><b>vgi-typesafe</b> · a <a href="https://query.farm/vgi/">VGI</a> worker by <a href="https://query.farm">Query.Farm</a></p>

[TypeSafe](https://docs.typesafe.ai/introduction) System One questions — **choice**,
**noul** and **score** — as DuckDB table functions you can `LATERAL` join against.

<p align="center">
  <a href="https://query.farm/products/orchard/connectors/typesafe/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://query.farm/media-kit/products/orchard/orchard-banner-dark.png">
      <img src="https://query.farm/media-kit/products/orchard/orchard-banner-light.png" alt="Documentation and hosting on Orchard: every function and table with runnable examples; run it yourself or let Query.Farm host it" width="640">
    </picture>
  </a>
</p>

## Quick start

```sql
SET allow_extension_repositories = 'allowed';

CREATE EXTENSION REPOSITORY IF NOT EXISTS query_farm
    WITH PREFIX 'https://duckdb-extensions.query.farm';

INSTALL vgi FROM query_farm;
LOAD vgi FROM query_farm;

ATTACH 'typesafe' AS typesafe (
  TYPE vgi,
  LOCATION 'uvx --from git+https://github.com/Query-farm/vgi-typesafe@v0.4.1 vgi-typesafe'
);

-- The result columns are built from the `questions` argument at bind time —
-- one typed STRUCT per question, then `usage`. DESCRIBE only binds, so this
-- runs without an API key and issues no request.
DESCRIBE SELECT *
FROM typesafe.main.ask(
  'a lost package',
  questions => {'dept': {'type': 'choice',
  'instructions': 'Which team?',
  'criteria': {'shipping': 'Delays and lost packages',
  'billing': 'Invoices'}},
  'urgent': {'type': 'noul',
  'instructions': 'Does this need a reply today?'}}
);

-- Route, flag and grade every row in one request each
SELECT t.id, a.dept.choice, a.urgent.noul
FROM (VALUES (1, 'My package is lost')) t(id, body),
     LATERAL typesafe.main.ask(
       t.body,
       questions => {'dept': {'type': 'choice',
       'instructions': 'Which team?',
       'criteria': {'shipping': 'Lost packages',
       'billing': 'Invoices'}},
       'urgent': {'type': 'noul',
       'instructions': 'Needs a reply today?'}}
     ) a;

-- Classify one text column with the single-question shorthand
SELECT choice, confidence
FROM typesafe.main.choice(
  'I was charged twice',
  instructions => 'Which team should handle this?',
  criteria => MAP {'shipping': 'Lost packages',
  'billing': 'Invoices'}
);
```

## Documentation

- **[Orchard: vgi-typesafe](https://query.farm/products/orchard/connectors/typesafe/)**: every function and table, with examples you can run, and setup for each way to run the worker (release binary, signed Docker image, or your own server).
- [Catalog reference](https://query.farm/products/orchard/connectors/typesafe/#catalog): the full list of functions and tables with their arguments and columns.
- [Executed notebooks](notebooks/README.md): worked analyses using the published worker.
- [What is VGI?](https://query.farm/vgi/): the protocol that connects workers like this one to DuckDB.

<p align="center">
  <a href="https://query.farm/vgi/"><img src="https://query.farm/media-kit/products/vgi/vgi-logo.png" alt="VGI: Vector Gateway Interface" width="160"></a>
</p>

## Development

```sh
make check   # everything CI runs: lint, unit tests, SQL tests, metadata lint
```

## License

MIT, see [LICENSE](LICENSE). Written by [Query.Farm](https://query.farm).

Copyright 2026 Query Farm LLC - https://query.farm
