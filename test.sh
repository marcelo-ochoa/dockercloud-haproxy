#!/bin/sh

set -e

echo ======================== Unit Test ==========================
python3 -m unittest discover -s tests/unit -v

if [ "$(uname -s)" != "Darwin" ]; then
    echo ==================== Integration Test on Legacy links =======================
    tests/test_legacy_links.sh
fi
