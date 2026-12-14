#!/usr/bin/env python3
"""Inject a CSS file into the WhatsApp Web page as a <style id=rei-ice>."""
import json, sys
sys.path.insert(0, '/tmp/opencode')
from cdp import WS, pick_target

path = sys.argv[1]
css = open(path).read()
t = pick_target()
ws = WS(t["webSocketDebuggerUrl"])
expr = """
(() => {
  const css = %s;
  let el = document.getElementById('rei-ice');
  if (!el) { el = document.createElement('style'); el.id = 'rei-ice'; (document.head || document.documentElement).appendChild(el); }
  el.textContent = css;
  return 'injected ' + css.length + ' chars, style tags=' + document.querySelectorAll('style#rei-ice').length;
})()
""" % json.dumps(css)
res = ws.call("Runtime.evaluate", {"expression": expr, "returnByValue": True})
print(res["result"].get("value"))
