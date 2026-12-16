"""Run the identity function from the command line."""

from __future__ import annotations

__all__: list[str] = ["main"]

import sys

from identityfunction import main

if __name__ == "__main__":
    sys.exit(main())
