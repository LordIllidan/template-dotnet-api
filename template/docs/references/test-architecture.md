# Test architecture: rules for the tests themselves

Gates trust the tests. A test that touches I/O, depends on the clock, asserts nothing or is skipped can be
green while checking nothing, or red at random, and an agent "fixes" it by weakening it. These rules are
architecture tests over the test code: `tests/*ArchitectureTests/TestArchitectureTests.cs` (`just arch`). They run in `just check` like the production
architecture tests; the change policy blocks edits to them (gate configuration).

| Rule | What is enforced |
|---|---|
| Mirror | `tests/*UnitTests/<Folder>/<Type>Tests.cs` for a Domain/Application type in namespace `*.<Folder>`; test namespace `*.UnitTests.<Folder>`; test doubles only in `Fakes/` or `Support/` |
| Isolation | UnitTests project references only Application/Domain and an allow-list of test packages; no `using` of EF Core, Npgsql, Testcontainers, ASP.NET Core, System.Net, System.IO, Infrastructure, Api; no `File.`, `Directory.`, `Environment.`, `HttpClient` |
| Determinism | no `DateTime(Offset).Now/UtcNow`, `TimeProvider.System`, `Thread.Sleep`, `Task.Delay`, `Random.Shared`, `new Random()`, `Stopwatch`: use `FakeTimeProvider` |
| Assertions | every `[Fact]`/`[Theory]` calls `.Should…()`, `Assert.*` or an `Expect*`/`Assert*` helper |
| Naming | `Subject_Condition_Expectation` (e.g. `Handle_UnknownId_ReturnsNotFound`) |
| No skips | no `Skip =`, `Assert.Skip*`, `SkipWhen/SkipUnless` |
| Integration | real PostgreSQL via `Support/ApiFactory`: no `UseInMemoryDatabase`, `UseSqlite`, own `WebApplicationFactory` |

Unit tests are the fast inner loop: no database, network, file system, real clock or sleeps, only the
production code of the inner layers and in-memory fakes. Everything that needs I/O is an integration or e2e
test, with its own rules above. A rule that blocks a legitimate test is changed by a human (and becomes part
of this document), never bypassed in the test.
