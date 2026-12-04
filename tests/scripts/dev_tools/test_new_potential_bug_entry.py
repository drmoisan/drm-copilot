"""Tests for new_potential_bug_entry Python rewrite."""

from __future__ import annotations

import argparse
from pathlib import Path
from typing import TYPE_CHECKING, Any, NoReturn

import pytest

from scripts.dev_tools import new_potential_bug_entry as mod

if TYPE_CHECKING:
    from collections.abc import Callable, Iterable

resolve_code_cli: Callable[
    [Callable[[str], str | None] | None, Callable[[str], str | None] | None],
    str | None,
] = vars(mod)["_resolve_code_cli"]
is_insiders_session: Callable[[Callable[[str], str | None] | None], bool] = vars(mod)[
    "_is_insiders_session"
]
insiders_signal_names: tuple[str, ...] = vars(mod)["_INSIDERS_SIGNAL_NAMES"]


class FakeFileSystem(mod.FileSystem):
    def __init__(self) -> None:
        self.files: dict[Path, str] = {}
        self.dirs: set[Path] = set()

    def ensure_dir(self, path: Path) -> None:
        self.dirs.add(path)

    def copy_file(self, src: Path, dest: Path) -> None:
        if src not in self.files:
            raise FileNotFoundError(src)
        self.files[dest] = self.files[src]

    def read_text(self, path: Path) -> str:
        return self.files[path]

    def write_text(self, path: Path, content: str) -> None:
        self.files[path] = content


def test_default_env_lookup_returns_none_when_empty(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setenv("TERM_PROGRAM", "")
    assert mod.default_env_lookup("TERM_PROGRAM") is None


def test_get_author_returns_repository_owner() -> None:
    """The default author is the literal 'repository owner' (issue #1270)."""
    assert mod.get_author() == "repository owner"
    assert mod.DEFAULT_AUTHOR == "repository owner"


def test_module_holds_no_git_config_lookup() -> None:
    """No git config lookup remains in the module (issue #1270)."""
    source = Path(mod.__file__).read_text(encoding="utf-8")
    assert "default_git_config_lookup" not in source
    assert '"config"' not in source


def test_create_bug_entry_writes_repository_owner_by_default() -> None:
    """A written entry carries '- Author: repository owner' (issue #1270)."""
    fs = FakeFileSystem()
    workspace = Path("/workspace")
    template_root = Path("/ext/feature-templates")
    fs.files[template_root / "bug" / "potential_bug.md"] = (
        "<bug-name> on YYYY-MM-DD by - Author: name"
    )

    created = mod.create_bug_entry(
        short_name="api-timeout",
        workspace=workspace,
        fs=fs,
        code_launcher=lambda _files: True,
        entry_date="2025-12-15",
        template_root=template_root,
        resolve_root=lambda _workspace: "docs/features",
    )

    assert fs.files[created].endswith("- Author: repository owner")


def test_validate_short_name_accepts_valid() -> None:
    mod.validate_short_name("api-timeout")


def test_validate_short_name_rejects_invalid() -> None:
    with pytest.raises(ValueError):
        mod.validate_short_name("Invalid Name")


def test_render_content_replaces_placeholders() -> None:
    template = "<bug-name> on YYYY-MM-DD by - Author: name"
    rendered = mod.render_content(template, "api-timeout", "2025-12-15", "Jane")
    assert rendered == "api-timeout on 2025-12-15 by - Author: Jane"


def test_default_code_launcher_runs_when_code_present(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    launched: list[list[str]] = []

    def fake_run(cmd: list[str], check: bool) -> None:  # noqa: ARG001
        launched.append(cmd)

    def code_available(_name: str) -> str:
        return "/usr/bin/code"

    monkeypatch.setattr(mod.shutil, "which", code_available)
    monkeypatch.setattr(mod.subprocess, "run", fake_run)
    monkeypatch.delenv("TERM_PROGRAM_VERSION", raising=False)
    monkeypatch.delenv("VSCODE_GIT_ASKPASS_MAIN", raising=False)
    monkeypatch.delenv("TERM_PROGRAM", raising=False)
    monkeypatch.delenv("VSCODE_IPC_HOOK_CLI", raising=False)

    assert mod.default_code_launcher([Path("file.md")]) is True
    assert launched == [["/usr/bin/code", "--reuse-window", "file.md"]]


def test_default_code_launcher_prefers_code_insiders_for_insiders_session(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """Prefer the Insiders CLI and reuse the current window when session signals it."""
    launched: list[list[str]] = []
    looked_up: list[str] = []

    def fake_run(cmd: list[str], check: bool) -> None:  # noqa: ARG001
        launched.append(cmd)

    def fake_which(name: str) -> str | None:
        looked_up.append(name)
        if name == "code-insiders":
            return "/usr/bin/code-insiders"
        if name == "code":
            return "/usr/bin/code"
        return None

    monkeypatch.setattr(mod.shutil, "which", fake_which)
    monkeypatch.setattr(mod.subprocess, "run", fake_run)
    monkeypatch.setenv("TERM_PROGRAM_VERSION", "1.110.0-insider")
    monkeypatch.delenv("VSCODE_GIT_ASKPASS_MAIN", raising=False)
    monkeypatch.delenv("TERM_PROGRAM", raising=False)
    monkeypatch.delenv("VSCODE_IPC_HOOK_CLI", raising=False)

    assert mod.default_code_launcher([Path("file.md")]) is True
    assert looked_up[0] == "code-insiders"
    assert launched == [["/usr/bin/code-insiders", "--reuse-window", "file.md"]]


def test_default_code_launcher_returns_false_when_missing(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    looked_up: list[str] = []

    def code_missing(name: str) -> None:
        looked_up.append(name)
        return None

    monkeypatch.setattr(mod.shutil, "which", code_missing)
    monkeypatch.delenv("TERM_PROGRAM_VERSION", raising=False)
    monkeypatch.delenv("VSCODE_GIT_ASKPASS_MAIN", raising=False)
    monkeypatch.delenv("TERM_PROGRAM", raising=False)
    monkeypatch.delenv("VSCODE_IPC_HOOK_CLI", raising=False)

    assert mod.default_code_launcher([Path("file.md")]) is False
    assert looked_up == ["code", "code-insiders"]


def test_create_bug_entry_writes_file_and_launches_code() -> None:
    fs = FakeFileSystem()
    workspace = Path("/workspace")
    template_path = workspace / "docs/features/templates/bug/potential_bug.md"
    target_dir = workspace / "docs/features/potential"
    target_path = target_dir / "2025-12-15-api-timeout.md"

    fs.files[template_path] = "<bug-name> on YYYY-MM-DD by - Author: name"
    launched: list[list[Path]] = []

    def launcher(files: Iterable[Path]) -> bool:
        launched.append(list(files))
        return True

    created = mod.create_bug_entry(
        short_name="api-timeout",
        workspace=workspace,
        fs=fs,
        author_provider=lambda: "Jane Doe",
        code_launcher=launcher,
        entry_date="2025-12-15",
    )

    assert created == target_path
    assert fs.files[target_path] == "api-timeout on 2025-12-15 by - Author: Jane Doe"
    assert launched == [[target_path]]


def test_create_bug_entry_warns_when_code_missing(
    capsys: pytest.CaptureFixture[str],
) -> None:
    fs = FakeFileSystem()
    workspace = Path("/workspace")
    template_path = workspace / "docs/features/templates/bug/potential_bug.md"
    target_path = workspace / "docs/features/potential/2025-12-15-api-timeout.md"
    fs.files[template_path] = "<bug-name> on YYYY-MM-DD"

    created = mod.create_bug_entry(
        short_name="api-timeout",
        workspace=workspace,
        fs=fs,
        author_provider=lambda: "Jane",
        code_launcher=lambda files: False,
        entry_date="2025-12-15",
    )

    captured = capsys.readouterr()
    assert "WARNING: VS Code" in captured.out
    assert str(target_path) in captured.out
    assert created == target_path


def test_real_filesystem_methods_are_invoked(monkeypatch: pytest.MonkeyPatch) -> None:
    calls: list[str] = []

    def fake_mkdir(self: Path, parents: bool, exist_ok: bool) -> None:  # noqa: ARG002
        calls.append("mkdir")

    def fake_copyfile(src: Path, dest: Path) -> None:
        calls.append(f"copy:{src}->{dest}")

    def fake_read_text(self: Path, encoding: str) -> str:  # noqa: ARG002
        calls.append("read_text")
        return "template"

    def fake_write_text(
        self: Path, content: str, encoding: str
    ) -> None:  # noqa: ARG002
        calls.append("write_text")

    monkeypatch.setattr(Path, "mkdir", fake_mkdir, raising=True)
    monkeypatch.setattr(mod.shutil, "copyfile", fake_copyfile)
    monkeypatch.setattr(Path, "read_text", fake_read_text, raising=True)
    monkeypatch.setattr(Path, "write_text", fake_write_text, raising=True)

    fs = mod.RealFileSystem()
    workspace = Path("/workspace")
    target_dir = workspace / "docs/features/potential"
    target = target_dir / "today-test.md"
    template = workspace / "docs/features/templates/bug/potential_bug.md"

    fs.ensure_dir(target_dir)
    fs.copy_file(template, target)
    _ = fs.read_text(target)
    fs.write_text(target, "x")

    assert calls[:1] == ["mkdir"]
    assert any(call.startswith("copy:") for call in calls)
    assert "read_text" in calls
    assert "write_text" in calls


def test_main_exits_on_invalid_short_name(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(
        mod,
        "parse_args",
        lambda: argparse.Namespace(short_name="Invalid Name", template_root=None),
    )
    with pytest.raises(SystemExit) as excinfo:
        mod.main()
    assert excinfo.value.code == 1


def test_main_exits_on_missing_template(monkeypatch: pytest.MonkeyPatch) -> None:
    def fake_create_bug_entry(*args: object, **kwargs: Any) -> NoReturn:  # noqa: ARG001
        raise FileNotFoundError("missing template")

    monkeypatch.setattr(
        mod,
        "parse_args",
        lambda: argparse.Namespace(short_name="api-timeout", template_root=None),
    )
    monkeypatch.setattr(mod, "create_bug_entry", fake_create_bug_entry)

    with pytest.raises(SystemExit) as excinfo:
        mod.main()
    assert excinfo.value.code == 1


def test_create_bug_entry_uses_template_root_when_provided() -> None:
    """When template_root is given, template resolves from template_root/bug/."""
    fs = FakeFileSystem()
    workspace = Path("/workspace")
    template_root = Path("/ext/feature-templates")
    template_path = template_root / "bug" / "potential_bug.md"
    fs.files[template_path] = "<bug-name> on YYYY-MM-DD by - Author: name"

    created = mod.create_bug_entry(
        short_name="api-timeout",
        workspace=workspace,
        fs=fs,
        author_provider=lambda: "Jane Doe",
        code_launcher=lambda files: True,
        entry_date="2025-12-15",
        template_root=template_root,
    )

    expected = workspace / "docs/features/potential/2025-12-15-api-timeout.md"
    assert created == expected
    assert fs.files[expected] == "api-timeout on 2025-12-15 by - Author: Jane Doe"


def test_create_bug_entry_falls_back_to_workspace_when_no_template_root() -> None:
    """When template_root is None, template resolves from workspace (default)."""
    fs = FakeFileSystem()
    workspace = Path("/workspace")
    workspace_template = (
        workspace / "docs" / "features" / "templates" / "bug" / "potential_bug.md"
    )
    fs.files[workspace_template] = "<bug-name> on YYYY-MM-DD"

    created = mod.create_bug_entry(
        short_name="api-timeout",
        workspace=workspace,
        fs=fs,
        author_provider=lambda: "Jane",
        code_launcher=lambda files: True,
        entry_date="2025-12-15",
        template_root=None,
    )

    assert created == workspace / "docs/features/potential/2025-12-15-api-timeout.md"


def test_create_bug_entry_writes_under_dev_root_when_resolved() -> None:
    """A resolved .dev root places the template and target under .dev."""
    fs = FakeFileSystem()
    workspace = Path("/workspace")
    fs.files[workspace / ".dev/templates/bug/potential_bug.md"] = "<bug-name>"
    resolved: list[Path] = []

    def resolve_root(path: Path) -> str:
        resolved.append(path)
        return ".dev"

    created = mod.create_bug_entry(
        short_name="api-timeout",
        workspace=workspace,
        fs=fs,
        author_provider=lambda: "Jane",
        code_launcher=lambda files: True,
        entry_date="2025-12-15",
        resolve_root=resolve_root,
    )

    assert created == workspace / ".dev/potential/2025-12-15-api-timeout.md"
    assert fs.files[created] == "api-timeout"
    assert resolved == [workspace]


def _clear_signal_variables(monkeypatch: pytest.MonkeyPatch) -> None:
    """Remove every Insiders signal variable so the session reads as non-Insiders."""
    for name in insiders_signal_names:
        monkeypatch.delenv(name, raising=False)


def _patch_launcher_seams(
    monkeypatch: pytest.MonkeyPatch, cli_path: str
) -> list[list[str]]:
    """Patch PATH lookup and subprocess execution; return the recorded commands."""
    launched: list[list[str]] = []

    def fake_run(cmd: list[str], check: bool) -> None:  # noqa: ARG001
        launched.append(cmd)

    def fake_which(_name: str) -> str:
        return cli_path

    monkeypatch.setattr(mod.shutil, "which", fake_which)
    monkeypatch.setattr(mod.subprocess, "run", fake_run)
    _clear_signal_variables(monkeypatch)
    return launched


def test_launcher_converts_backslashes_to_forward_slashes(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """Backslash separators in a file path are passed to the CLI as forward slashes."""
    launched = _patch_launcher_seams(monkeypatch, "/usr/bin/code")

    result = mod.default_code_launcher([Path("docs\\a.md")])

    assert result is True
    assert launched == [["/usr/bin/code", "--reuse-window", "docs/a.md"]]


def test_launcher_passes_every_file_after_reuse_window(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """Every file argument follows --reuse-window in the supplied order."""
    launched = _patch_launcher_seams(monkeypatch, "/usr/bin/code")

    result = mod.default_code_launcher([Path("docs\\a.md"), Path("docs\\b.md")])

    assert result is True
    assert launched == [["/usr/bin/code", "--reuse-window", "docs/a.md", "docs/b.md"]]


def test_launcher_cli_fallback_uses_code_when_insiders_cli_missing() -> None:
    """An Insiders session falls back to code when code-insiders does not resolve."""
    probed: list[str] = []

    def which_lookup(name: str) -> str | None:
        probed.append(name)
        return "/usr/bin/code" if name == "code" else None

    def env_lookup(_name: str) -> str | None:
        return "1.110.0-insider"

    resolved = resolve_code_cli(which_lookup, env_lookup)

    assert resolved == "/usr/bin/code"
    assert probed == ["code-insiders", "code"]


def test_launcher_cli_fallback_uses_insiders_when_code_missing() -> None:
    """A non-Insiders session falls back to code-insiders when code does not resolve."""
    probed: list[str] = []

    def which_lookup(name: str) -> str | None:
        probed.append(name)
        return "/usr/bin/code-insiders" if name == "code-insiders" else None

    def env_lookup(_name: str) -> str | None:
        return None

    resolved = resolve_code_cli(which_lookup, env_lookup)

    assert resolved == "/usr/bin/code-insiders"
    assert probed == ["code", "code-insiders"]


@pytest.mark.parametrize("signal_name", insiders_signal_names)
def test_launcher_insiders_detected_for_each_signal_variable(signal_name: str) -> None:
    """Each supported signal variable alone marks the session as Insiders."""

    def env_lookup(name: str) -> str | None:
        return "1.110.0-insider" if name == signal_name else None

    assert is_insiders_session(env_lookup) is True


def test_launcher_insiders_not_detected_without_insider_marker() -> None:
    """Signal values lacking the insider marker do not mark the session as Insiders."""

    def env_lookup(_name: str) -> str | None:
        return "vscode"

    assert is_insiders_session(env_lookup) is False
