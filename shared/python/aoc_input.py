import sys
from pathlib import Path


def read_input(source, argv=None):
    """Read puzzle input beside a day script, or from an optional CLI arg."""
    args = sys.argv[1:] if argv is None else list(argv)
    base = Path(source)
    if not args:
        path = base.with_suffix(".txt")
    elif args == ["--example"]:
        path = base.with_suffix(".example.txt")
    elif len(args) == 1 and not args[0].startswith("-"):
        path = Path(args[0])
    else:
        sys.exit(f"Usage: {base.name} [--example | INPUT_PATH]")

    try:
        return path.read_text()
    except FileNotFoundError:
        sys.exit(f"Missing puzzle input: {path}")
    except OSError as error:
        sys.exit(f"Could not read puzzle input: {error}")
