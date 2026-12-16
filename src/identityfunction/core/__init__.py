"""Implement the identity function and its command-line interface."""

from __future__ import annotations

__all__: list[str] = ["identityfunction", "main", "parse_args", "run"]

import argparse
from importlib import metadata
from typing import TYPE_CHECKING, Any, TypeVar

if TYPE_CHECKING:
    from collections import abc

Value = TypeVar("Value")


def identityfunction(value: Value, /) -> Value:
    """Return the given value unchanged."""
    return value


def main(args: abc.Iterable[str] | None = None) -> int:
    """Run the command-line interface and return an exit status."""
    kwargs: dict[str, Any]
    space: argparse.Namespace
    value: str
    try:
        space = parse_args(args)
        kwargs = vars(space)
        value = kwargs.pop("value")
        run(value, **kwargs)
    except SystemExit as exit:
        if isinstance(exit.code, int):
            return int(exit.code)
        else:
            return int(exit.code is not None)
    except BaseException:
        return 1
    else:
        return 0


def parse_args(args: abc.Iterable[str] | None = None) -> argparse.Namespace:
    """Parse the command-line arguments."""
    parser: argparse.ArgumentParser
    version: str
    parser = argparse.ArgumentParser(
        add_help=False,
        description="This command applies the identity function.",
        fromfile_prefix_chars="@",
        prog="identityfunction",
    )
    version = "%(prog)s, version " + metadata.version("identityfunction")
    parser.add_argument(
        "-V",
        "--version",
        action="version",
        help="show the version and abort",
        version=version,
    )
    parser.add_argument(
        "-h",
        "--help",
        action="help",
        help="show this message and abort",
    )
    parser.add_argument("value")
    return parser.parse_args(args)


def run(value: object, /) -> None:
    """Print the given value."""
    print(value)
