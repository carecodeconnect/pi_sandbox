"""The rules every generated HTML page must meet, as a check that tests can run.

Pages are for people, often on a phone, and are opened straight from disk or shown
inside an agent thread: so they carry their own styles, fit a narrow screen, run no
scripts and fetch nothing from the network.
"""

import re

_EXTERNAL = re.compile(r"""(?:src|href)\s*=\s*["'](?:https?:)?//""", re.IGNORECASE)
_CSS_FETCH = re.compile(r"@import|url\(\s*[\"']?(?:https?:)?//", re.IGNORECASE)
_LOCAL_FILE = re.compile(r"""(?:src|href)\s*=\s*["'](?!data:|#)[^"']+["']""", re.IGNORECASE)


def problems(html: str, *, single_file: bool = False) -> list[str]:
    """Return the rules HTML breaks; an empty list means the page is fine.

    With SINGLE_FILE, the page must also not point at any other file, so it can be
    sent or shown on its own.
    """
    found = []
    lowered = html.lower()
    if 'name="viewport"' not in lowered:
        found.append("no viewport meta tag: the page will not fit a phone screen")
    if "<title>" not in lowered:
        found.append("no <title>")
    if "<script" in lowered:
        found.append("contains a <script>: generated pages run no code")
    if _EXTERNAL.search(html) or _CSS_FETCH.search(html):
        found.append("loads something from the network")
    if single_file and _LOCAL_FILE.search(html):
        found.append("points at another file: a single-file page must embed everything")
    return found
