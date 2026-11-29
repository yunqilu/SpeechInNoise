#!/usr/bin/env bash
# Same rule as CLAUDE.md / CI: the Whisper tests are left out unless the image
# was built WITH_WHISPER=1, and any other "skipped" test counts as a failure.
set -o pipefail
ignore=()
if ! python -c "import whisper" 2>/dev/null; then
  ignore=(--ignore=asr_test.py --ignore=offline_asr_test.py --ignore=offline_asr_whisper_test.py)
fi
pytest -rs "${ignore[@]}" "$@" | tee /tmp/pytest.log
status=$?
if grep -qE "[0-9]+ skipped" /tmp/pytest.log; then
  echo "ERROR: some tests were skipped (a skip is not a pass)"; exit 1
fi
exit $status
