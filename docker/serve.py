"""Container entry point: serve capstone/run_local.py's app on 0.0.0.0.

run_local.py binds to 127.0.0.1, which is unreachable from outside a
container. Importing it (instead of running it) reuses its app unchanged,
so nothing in capstone/ has to be edited for Docker.
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "capstone"))

import run_local  # noqa: E402  (chdirs to ROOT, parses absl flags, builds app)

if __name__ == "__main__":
    from werkzeug.serving import run_simple
    port = int(os.environ.get("PORT", 8000))
    print(f"Open http://localhost:{port}/jnd/index.html  (Ctrl-C to stop)")
    run_simple("0.0.0.0", port, run_local.app, threaded=True)
