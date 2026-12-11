#!/usr/bin/env bash
set -euo pipefail

PYTHON="python3.12"
RUN_APP="false"

log() {
    printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"
}

die() {
    log "ERROR: $*" >&2
    exit 1
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --python)
            [[ $# -ge 2 ]] || die "missing Python path"
            PYTHON="$2"
            shift 2
            ;;
        --run)
            RUN_APP="true"
            shift
            ;;
        -h|--help)
            echo "usage: $0 [--python PATH] [--run]"
            exit 0
            ;;
        *)
            die "unknown option: $1"
            ;;
    esac
done

command -v "$PYTHON" >/dev/null || die "$PYTHON not found"

"$PYTHON" -c '
import sys
if sys.version_info < (3, 12):
    sys.exit(1)
' || die "Python 3.12 or newer is required"

if [[ ! -d .venv ]]; then
    log "creating virtual environment"
    "$PYTHON" -m venv .venv
fi

source .venv/bin/activate

pip install --quiet --upgrade pip

[[ -f requirements.txt ]] || die "requirements.txt not found"

pip install --quiet -r requirements.txt

log "dependencies installed: $(pip list 2>/dev/null | wc -l) packages"

if [[ "$RUN_APP" == "true" ]]; then
    log "starting the application on http://127.0.0.1:5000"
    flask --app app run --debug
fi

log "Setup completed successfully"

