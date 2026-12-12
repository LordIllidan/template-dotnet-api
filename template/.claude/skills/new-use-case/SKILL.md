---
name: new-use-case
description: Add a new API capability (use case + endpoint, possibly a new entity and migration) following this repo's layered architecture. Use when asked to add an endpoint, command, query or business rule.
---

# Adding a use case

1. **Plan first** for anything larger than one endpoint: create
   `docs/exec-plans/active/<topic>.md` from `docs/exec-plans/TEMPLATE.md`. Decide the HTTP contract
   (path, method, request/response, error codes) before coding: it is public.
2. **Domain** (`src/*.Domain/<Feature>/`): put the business rule in the entity (method returning
   `Result<T>`), add new failures to `<Entity>Errors` with a stable `code`. No framework types.
3. **Application** (`src/*.Application/Features/<Feature>/<UseCase>.cs`): copy an existing use case:
   `public static class <UseCase> { record Command|Query; sealed class Handler { HandleAsync(..., CancellationToken) } }`.
   New I/O needs a port (interface) here and an adapter in Infrastructure. Handlers are registered
   automatically.
4. **Infrastructure**: adapters are `internal sealed`; EF mappings in `Persistence/Configurations/`.
   Changed entities/mappings: `just db-migration-add <Name>` and read the generated migration
   (expand/contract for existing data).
5. **Api** (`src/*.Api/Features/<Feature>/`): one `<Feature>Endpoints` static class per feature;
   `public sealed record` `*Request` / `*Response` contracts (validation attributes on the request);
   `.WithName("VerbNoun").WithSummary(...)`, `.ProducesProblem(...)` for every error status.
   Map `Error` with `ToProblem()`. Never return entities.
6. **Tests**: `tests/*UnitTests/<Feature>/<UseCase>Tests.cs` (success + every error, with
   `InMemory...` fakes and `FakeTimeProvider`); `tests/*IntegrationTests/<Feature>/<Feature>EndpointsTests.cs`
   (status codes, problem details, persistence round trip). The architecture tests check both exist.
7. **Verify**: `just check` (format, analyzers, all tests incl. API standards on
   `docs/api/openapi.json`). Commit the regenerated `docs/api/openapi.json` with the change.
