from __future__ import annotations

__all__: list[str] = ["main", "parse_args", "run"]

import getopt
import logging
import sys
from importlib import metadata
from typing import TYPE_CHECKING, Any, Literal

from toml_utils import canonicalize, toml_get

if TYPE_CHECKING:
    from collections import abc


def main(args: abc.Iterable[str] | None = None) -> int:
    subargs: list[str]
    submains: dict[str, abc.Callable[..., int]]
    try:
        subargs = parse_args(args)
        if not subargs:
            return 0
        submains = dict(
            canonicalize=canonicalize.main,
            toml_get=toml_get.main,
        )
        return submains[subargs[0]](args=subargs[1:])
    except BaseException as exc:
        print("ERROR!", file=sys.stderr)
        print_usage()
        logging.exception(exc)
        return 1


def parse_args(args: abc.Iterable[str] | None = None) -> list[str]:
    optionals: list[tuple[str, str]]
    positionals: list[str]
    prog: str
    optionals, positionals = getopt.getopt(
        args=list(sys.argv[1:] if args is None else args),
        longopts=["version", "help"],
        shortopts="Vh",
    )
    if optionals and optionals[0][0] in ("-h", "--help"):
        print_usage(prog="toml_utils")
        print(file=sys.stderr)
        print_help()
        return []
    if optionals and optionals[0][0] in ("-V", "--version"):
        prog = "toml_utils"
        print(
            f"{prog}, version " + metadata.version("toml-utils"),
            file=sys.stderr,
        )
        return []
    if positionals:
        return positionals
    raise getopt.GetoptError("Positional argument 'util' is required.")


def print_help() -> None:
    cell: str
    desc: str
    just: int
    justs: list[int]
    line: str
    row: list[str]
    rows: list[list[str]]
    desc = "Help use TOML."
    rows = list()
    rows.append([desc])
    rows.append([])
    rows.append(["util", "Choose util: canonicalize, toml_get."])
    rows.append([])
    rows.append(["flags:"])
    rows.append(["  -V, --version", "Show the version and return."])
    rows.append(["  -h, --help", "Show this help message and return."])
    justs = list()
    for row in rows:
        justs += [6] * (len(row) - len(justs))
        for i, cell in enumerate(row):
            justs[i] = max(justs[i], len(cell))
    for row in rows:
        line = ""
        for just, cell in zip(justs, row):
            line += cell.ljust(just)
            line += "  "
        print(line[:-2], file=sys.stderr)


def print_usage(prog: str | None = None) -> None:
    prog_: str
    prog_ = str(sys.argv[0] if prog is None else prog)
    print(f"usage: {prog_} [-V] [-h] util ...", file=sys.stderr)


def run(
    util: Literal["canonicalize", "toml_get"],
    /,
    *args: Any,
    **kwargs: Any,
) -> None:
    subruns: dict[str, Any]
    subruns = dict(
        canonicalize=canonicalize.run,
        toml_get=toml_get.run,
    )
    subruns[util](*args, **kwargs)


if __name__ == "__main__":
    sys.exit(main())
