"""Harness self-test fixture check that harness-python.yml runs (issue #1247)."""


def greeting(name: str) -> str:
    """Return the greeting for a name."""
    return f"Hello, {name}."


def check_greeting_names_the_person() -> None:
    """The greeting names the person it addresses."""
    assert greeting("Ada") == "Hello, Ada."
