#!/usr/bin/env python3
"""Keep the REI ICE stylesheet injected into WhatsApp Web (Whatsie).

Connects to the QtWebEngine DevTools endpoint, installs the stylesheet into
every new document and re-applies it to the live page. Reconnects when the
page target changes (reload, renderer restart) and hot-reloads the CSS file
when it changes on disk.
"""
import json
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cdp import WS, pick_target  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
CSS_PATH = os.path.join(HERE, "rei-whatsapp.css")


def build_source(css):
    # Runs before every document loads and keeps a single <style id="rei-ice">.
    return """
(function () {
  var css = %s;
  function apply() {
    var root = document.head || document.documentElement;
    if (!root) { return; }
    var el = document.getElementById('rei-ice');
    if (!el) {
      el = document.createElement('style');
      el.id = 'rei-ice';
      el.setAttribute('data-rei', 'ice');
    }
    if (el.textContent !== css) { el.textContent = css; }
    if (el.parentNode !== root) { root.appendChild(el); }
  }
  apply();
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', apply, { once: true });
  }
  var n = 0;
  var timer = setInterval(function () {
    apply();
    if (++n > 60) { clearInterval(timer); }
  }, 500);
})();
""" % json.dumps(css)


def main():
    deadline = time.time() + 180
    while time.time() < deadline:
        try:
            if pick_target():
                break
        except Exception:
            pass
        time.sleep(1)
    else:
        print("no WhatsApp target after 180s", flush=True)
        return 1

    current_id = None
    ws = None
    script_id = None
    mtime = 0.0
    source = ""
    while True:
        try:
            t = pick_target()
            if not t:
                time.sleep(2)
                continue
            if t["id"] != current_id:
                ws = WS(t["webSocketDebuggerUrl"])
                ws.call("Page.enable", timeout=10)
                current_id = t["id"]
                script_id = None
                mtime = 0.0
                print("attached to target", current_id, flush=True)

            try:
                new_mtime = os.path.getmtime(CSS_PATH)
            except OSError:
                new_mtime = mtime
            if new_mtime != mtime:
                mtime = new_mtime
                source = build_source(open(CSS_PATH).read())
                if script_id:
                    try:
                        ws.call("Page.removeScriptToEvaluateOnNewDocument",
                                {"identifier": script_id}, timeout=10)
                    except Exception:
                        pass
                res = ws.call("Page.addScriptToEvaluateOnNewDocument",
                              {"source": source, "runImmediately": True}, timeout=10)
                script_id = res.get("identifier")
                ws.call("Runtime.evaluate", {"expression": source}, timeout=20)
                print("stylesheet loaded", len(source), "chars", flush=True)
            else:
                ws.call("Runtime.evaluate", {"expression": source}, timeout=20)
            time.sleep(5)
        except Exception as e:
            print("reconnect:", e, flush=True)
            ws = None
            current_id = None
            script_id = None
            time.sleep(3)


if __name__ == "__main__":
    sys.exit(main())
