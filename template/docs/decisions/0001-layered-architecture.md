# 0001: Layered projects with vertical slices, enforced by tests

## Status

Accepted (template default).

## Context

Most code will be written by AI agents. Rules must be checked mechanically, and a feature should be
readable in one place.

## Decision

- Four projects (Domain, Application, Infrastructure, Api) so the compiler enforces dependency direction.
- Vertical slices inside Application/Api (`Features/<Feature>/`), one file per use case.
- Plain handler classes instead of a mediator library; `Result<T>` for expected failures.
- Architecture, convention and API-standard tests in a dedicated test project; analyzers as errors.

## Consequences

- More projects than a single-project minimal API, but misplaced code fails the build or `just arch`.
- New cross-cutting behaviour (logging, transactions) is added explicitly in handlers or Hosting, not via
  pipeline behaviours.
