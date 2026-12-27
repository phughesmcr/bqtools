# bqweb

Plays Quake and Hexen II in a web page, for one player. It's the same game as [bqwindow](../bqwindow/README.md), as WebAssembly.

```bash
sh apps/bqweb/page.sh ~/librequake
python3 -m http.server --bind 127.0.0.1 --directory bqweb-page
```

The script makes a folder, `bqweb-page`, with all that the page needs. Then open <http://127.0.0.1:8000>. [Play in a web page](../../docs/playing/browser.md) has the rest: what to play, what the script needs, LibreQuake's licence, and the limits.
