#!/usr/bin/env python3
"""Launch the Structura2 static site with nothing but Python (standard library only).

Usage:
    python serve_site.py [--port PORT] [--no-browser] [--dir SITE_DIR]

The script serves the ShinyLive build (the 'site' folder next to this file) on
http://localhost:PORT/ and opens it in the default browser. All computation runs
inside the browser (WebR); no R installation and no internet connection are needed.
Stop the server with Ctrl+C (or close the console window).
"""

import argparse
import errno
import functools
import http.server
import mimetypes
import os
import sys
import threading
import webbrowser

DEFAULT_PORT = 8100
PORT_ATTEMPTS = 20

# Older Python versions (and some Windows registry settings) do not map these extensions;
# WebAssembly streaming compilation requires the exact 'application/wasm' type.
EXTRA_TYPES = {
    ".wasm": "application/wasm",
    ".js": "text/javascript",
    ".mjs": "text/javascript",
    ".json": "application/json",
    ".css": "text/css",
    ".svg": "image/svg+xml",
}


class SiteRequestHandler(http.server.SimpleHTTPRequestHandler):
    """Static file handler with fixed MIME types and quiet logging."""

    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, **EXTRA_TYPES}

    def log_message(self, format, *args):  # noqa: A002 - signature defined by the base class
        # Only report errors; a normal start-up issues hundreds of requests.
        if len(args) >= 2 and str(args[1]).startswith(("4", "5")):
            sys.stderr.write("%s - %s\n" % (self.address_string(), format % args))


class SiteServer(http.server.ThreadingHTTPServer):
    """Threading HTTP server that does not share its port on Windows.

    ThreadingHTTPServer sets allow_reuse_address, which maps to SO_REUSEADDR. On Windows that
    option lets a second server bind a port that is already in use, so the busy-port fallback
    below would never trigger. POSIX keeps it so a restart can rebind a port in TIME_WAIT.
    """

    allow_reuse_address = sys.platform != "win32"


def find_site_dir(explicit_dir):
    """Return the directory containing index.html, or exit with a helpful message."""
    script_dir = os.path.dirname(os.path.abspath(__file__))
    candidates = [explicit_dir] if explicit_dir else [os.path.join(script_dir, "site"), script_dir]
    for candidate in candidates:
        if candidate and os.path.isfile(os.path.join(candidate, "index.html")):
            return os.path.abspath(candidate)
    sys.exit(
        "Error: could not find the Structura2 site (index.html).\n"
        "Place this script next to the 'site' folder from the downloaded ZIP, "
        "or pass the folder with --dir PATH."
    )


def start_server(site_dir, first_port):
    """Bind to the first free port starting at first_port and return the server."""
    handler = functools.partial(SiteRequestHandler, directory=site_dir)
    for port in range(first_port, first_port + PORT_ATTEMPTS):
        try:
            return SiteServer(("127.0.0.1", port), handler)
        except OSError as e:
            # Windows reports a busy or reserved (excluded) port as WSAEACCES (10013, surfaced
            # as PermissionError with errno EACCES) or WSAEADDRINUSE (10048).
            in_use = (
                e.errno in (errno.EADDRINUSE, errno.EACCES, getattr(errno, "WSAEADDRINUSE", -1))
                or getattr(e, "winerror", None) in (10013, 10048)
            )
            if not in_use:
                raise
    sys.exit(
        "Error: ports %d-%d are all in use. Try another port with --port PORT."
        % (first_port, first_port + PORT_ATTEMPTS - 1)
    )


def main():
    parser = argparse.ArgumentParser(description="Serve the Structura2 static site locally.")
    parser.add_argument("--port", type=int, default=DEFAULT_PORT, help="first port to try (default: 8100)")
    parser.add_argument("--no-browser", action="store_true", help="do not open a browser automatically")
    parser.add_argument("--dir", default=None, help="site folder containing index.html")
    args = parser.parse_args()

    for ext, mime in EXTRA_TYPES.items():
        mimetypes.add_type(mime, ext)

    site_dir = find_site_dir(args.dir)
    server = start_server(site_dir, args.port)
    # 'localhost' is a secure context, which ShinyLive's service worker requires.
    url = "http://localhost:%d/" % server.server_address[1]

    print("Structura2 is running at %s" % url)
    print("Serving: %s" % site_dir)
    print("Press Ctrl+C (or close this window) to stop.")

    if not args.no_browser:
        threading.Timer(0.5, webbrowser.open, args=(url,)).start()

    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopped.")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
