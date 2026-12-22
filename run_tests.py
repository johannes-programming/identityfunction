"""Run the identity function test suite."""

from __future__ import annotations

__all__: list[str] = ["main"]

import sys

import identityfunction.tests


def main() -> int:
    """Return an exit status for the test suite."""
    return int(not identityfunction.tests.test())


if __name__ == "__main__":
    sys.exit(main())
