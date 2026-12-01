# Task Check: P9-T1

Timestamp: 2026-11-29T17-44
Command: sh SCRATCH/issue-1244-dotnet.sh dotnet-modern (in the fixture root: dotnet new sln and dotnet sln add once, dotnet restore, dotnet format --verify-no-changes --no-restore, dotnet build --no-restore --configuration Release, dotnet test --no-build --configuration Release --collect:"XPlat Code Coverage")
EXIT_CODE: 0
Output Summary:
- Created under `tests/fixtures/harness-ci/dotnet-modern/`: `HarnessFixture.sln`, `Directory.Build.props` (`Nullable` enable, `TreatWarningsAsErrors` true), `src/HarnessFixture/HarnessFixture.csproj` (`net10.0`), `src/HarnessFixture/Greeting.cs`, `tests/HarnessFixture.Tests/HarnessFixture.Tests.csproj` (pinned `Microsoft.NET.Test.Sdk` 17.14.1, `MSTest.TestAdapter` and `MSTest.TestFramework` 3.10.4, `coverlet.collector` 6.0.4), `tests/HarnessFixture.Tests/GreetingTests.cs` (`[TestClass]`, two `[TestMethod]` cases in Arrange-Act-Assert form).
- Local SDK 10.0.403 present: restore exit 0, format check exit 0, build 0 warnings and 0 errors, test 2 passed and 0 failed, and a `coverage.cobertura.xml` was collected.
- Build and coverage output (`bin/`, `obj/`, `artifacts/`) is ignored by `.gitignore` lines G03 to G05; `git status --porcelain --untracked-files=all` lists only the six source files.
- Selection rule: no repository test reads the fixture folder; the fixture's own toolchain is the check.
