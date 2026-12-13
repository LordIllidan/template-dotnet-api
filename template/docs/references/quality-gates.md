# Quality gates

| Layer | When | What | Where |
|---|---|---|---|
| L0 | after each agent edit | CSharpier on the edited `.cs` file | `.claude/hooks/format-file.sh` |
| L1 | agent stops / git push | `just check-fast` (format, build with analyzers, unit + architecture tests); pre-commit: CSharpier, gitleaks | Stop hook, `lefthook.yml` |
| L2 | every PR | `just check` (+ integration tests, coverage, contract drift), locked restore, oasdiff breaking changes, image build + smoke + SBOM + Grype, gitleaks, osv-scanner, zizmor, actionlint, hadolint, Opengrep, CodeQL | `.github/workflows/ci.yml`, `security.yml` |
| L3 | weekly / manual | security scans on schedule, Stryker.NET mutation testing, Renovate (3-day cooldown) | `security.yml`, `mutation.yml`, `renovate.json` |
| System | system wrapper repo | contract tests against consumers, composed e2e, DAST (ZAP API scan) on the ephemeral environment | system repo |

## What each tool guards

| Concern | Tool | Config | Fails on |
|---|---|---|---|
| Dependency direction between layers | project references | `*.csproj` | build |
| Layers vs frameworks, feature isolation | ArchUnitNET | `tests/*ArchitectureTests/LayerTests.cs` | `just arch` |
| Use case shape, entity encapsulation, ports/adapters, DI, tests per use case/endpoint | xUnit + reflection | `tests/*ArchitectureTests/ConventionTests.cs`, `TestCoverageConventionTests.cs` | `just arch` |
| HTTP API standards (paths, operationIds, problem details, methods, contracts, auth) | xUnit on `docs/api/openapi.json` | `ApiStandardsTests.cs`, [api-standards.md](api-standards.md) | `just arch` |
| API backward compatibility | oasdiff vs base branch; committed contract drift | `ci.yml`, `just contract-check` | PR |
| Correctness, security, performance, async, naming | .NET analyzers `latest-all`, SonarAnalyzer, Roslynator, IDE rules; warnings = errors | `Directory.Build.props`, `.editorconfig` | `just build` |
| Forbidden APIs (clock, `Guid.NewGuid`, raw SQL, `Console`, `new HttpClient`, `EnsureCreated`) | BannedApiAnalyzers | `BannedSymbols.txt` | `just build` |
| Formatting | CSharpier | `.csharpierrc.json` | `just fmt-check` |
| Behaviour | xUnit v3 unit tests (fakes, `FakeTimeProvider`) | `tests/*UnitTests` | `just test-unit` |
| Coverage (line 80%, branch 75%; generated code and migrations excluded) | Microsoft code coverage + ReportGenerator | `just coverage`, `scripts/check-coverage.sh` | `just check` |
| Authorization per endpoint | `RequireScope` + `ApiStandardsTests.Operations_RequireAScope` + integration test (403) | `Api/Hosting/ScopeAuthorization.cs` | `just arch` |
| HTTP + database | WebApplicationFactory + Testcontainers PostgreSQL | `tests/*IntegrationTests` | `just test-integration` |
| Test strength | Stryker.NET | `just mutation` | weekly |
| Vulnerable packages | NuGetAudit (all, transitive, low+) | `Directory.Build.props` | restore/build |

## Security

| Kind | Tool | When |
|---|---|---|
| Secrets | gitleaks | commit (if installed), PR |
| Dependencies (SCA) | NuGetAudit (build), osv-scanner (lock files), Grype (image SBOM from Syft) | build, PR, weekly |
| SAST | Opengrep (community C# rules + `.opengrep/*.yml`), CodeQL (needs GHAS on private repos) | PR |
| CI / container config | zizmor, actionlint, hadolint | PR |
| Runtime hardening | chiseled non-root image, auth required by default, problem details without internals | image job, integration tests |

## Enforcement

CI only reports until GitHub blocks the merge. Once per repository a repo admin runs `just protect`
(`scripts/protect-github.sh`): a ruleset on the default branch with pull requests only, every pull request
check from `.github/workflows` required on the latest commit, no force-push or deletion and no bypass, plus
the `approved:<kind>` labels. Re-run it after adding or renaming a workflow job. `just protect 1` also
requires one approving review (use it as soon as a second person reviews). Rulesets on private repositories
need GitHub Pro or Team; without them the gates are advisory and only the local hooks below hold.

Locally, the agent cannot commit, push or merge on the default branch (PreToolUse hook
`.claude/hooks/protect-branch.sh`, `gh pr merge` denied) and lefthook refuses a push to main
(`scripts/check-push-target.sh`; creating the branch in a new repository is allowed).

## Agent harness

Gates against "fake green" (edited/skipped tests, suppressions, gate changes, new dependencies, oversized
changes, tests that never failed, flaky tests, endless fix loops): [agent-harness.md](agent-harness.md). Material for the human reviewer
(review pack, PR description, visual QA): [change-review.md](change-review.md). Rules for the
test code itself (isolation, determinism, assertions): [test-architecture.md](test-architecture.md).
