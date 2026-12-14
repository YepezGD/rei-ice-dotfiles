(() => {
  // ---------- helpers ----------
  const REI = {
    ink0: [4, 6, 11], ink1: [7, 10, 18], ink2: [11, 17, 24], ink3: [16, 26, 36],
    ink4: [22, 35, 47], ink5: [27, 49, 66], steel: [63, 127, 164],
    ice: [90, 174, 224], iceHi: [169, 216, 242], text: [232, 242, 250],
  };
  const RAMP = [
    [0.00, REI.ink0], [0.07, REI.ink1], [0.16, REI.ink2], [0.28, REI.ink3],
    [0.40, REI.ink4], [0.50, REI.ink5], [0.585, REI.steel], [0.70, REI.ice],
    [0.84, REI.iceHi], [1.00, REI.text],
  ];
  const CYAN_RAMP = [
    [0.00, [8, 20, 28]], [0.12, [12, 38, 52]], [0.30, [21, 63, 86]],
    [0.48, [35, 100, 134]], [0.62, [63, 141, 180]], [0.78, REI.ice],
    [0.90, REI.iceHi], [1.00, [232, 242, 250]],
  ];
  function lut(t, ramp) {
    for (let i = 1; i < ramp.length; i++) {
      if (t <= ramp[i][0]) {
        const [t0, c0] = ramp[i - 1], [t1, c1] = ramp[i];
        const k = (t - t0) / (t1 - t0 || 1);
        return [0, 1, 2].map(j => Math.round(c0[j] + (c1[j] - c0[j]) * k));
      }
    }
    return ramp[ramp.length - 1][1];
  }
  function toHex(c) { return '#' + c.map(v => Math.max(0, Math.min(255, v)).toString(16).padStart(2, '0')).join(''); }
  function rgbToHsl(r, g, b) {
    r /= 255; g /= 255; b /= 255;
    const mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn;
    let h = 0, s = 0, l = (mx + mn) / 2;
    if (d) {
      s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
      if (mx === r) h = ((g - b) / d + (g < b ? 6 : 0)) / 6;
      else if (mx === g) h = ((b - r) / d + 2) / 6;
      else h = ((r - g) / d + 4) / 6;
    }
    return [h * 360, s, l];
  }
  function relLum(r, g, b) {
    const f = v => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); };
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
  }
  function parseColor(v) {
    v = (v || '').trim();
    let m = v.match(/^#([0-9a-f]{3,8})$/i);
    if (m) {
      let h = m[1];
      if (h.length === 3) h = h.split('').map(c => c + c).join('');
      const a = h.length === 8 ? parseInt(h.slice(6, 8), 16) / 255 : 1;
      return { r: parseInt(h.slice(0, 2), 16), g: parseInt(h.slice(2, 4), 16), b: parseInt(h.slice(4, 6), 16), a };
    }
    m = v.match(/^rgba?\(([^)]+)\)$/i);
    if (m) {
      const p = m[1].split(/[,\/\s]+/).filter(Boolean).map(Number);
      if (p.length >= 3 && p.slice(0, 3).every(n => !isNaN(n))) {
        return { r: p[0], g: p[1], b: p[2], a: p.length > 3 ? p[3] : 1 };
      }
    }
    m = v.match(/^hsla?\(([^)]+)\)$/i);
    if (m) {
      const p = m[1].split(/[,\/\s]+/).filter(Boolean);
      const h = parseFloat(p[0]), s = parseFloat(p[1]) / 100, l = parseFloat(p[2]) / 100;
      const a = p.length > 3 ? parseFloat(p[3]) : 1;
      const c = (1 - Math.abs(2 * l - 1)) * s, x = c * (1 - Math.abs(((h / 60) % 2) - 1)), mm = l - c / 2;
      let r = 0, g = 0, b = 0;
      if (h < 60) [r, g, b] = [c, x, 0]; else if (h < 120) [r, g, b] = [x, c, 0];
      else if (h < 180) [r, g, b] = [0, c, x]; else if (h < 240) [r, g, b] = [0, x, c];
      else if (h < 300) [r, g, b] = [x, 0, c]; else [r, g, b] = [c, 0, x];
      return { r: Math.round((r + mm) * 255), g: Math.round((g + mm) * 255), b: Math.round((b + mm) * 255), a };
    }
    return null;
  }
  function reiColor({ r, g, b, a }) {
    const [h, s, l] = rgbToHsl(r, g, b);
    const lum = relLum(r, g, b);
    let out;
    if (s < 0.085) out = lut(lum, RAMP);                       // neutral chrome
    else if (h >= 62 && h <= 185) out = lut(lum, CYAN_RAMP);   // WhatsApp greens -> ice
    else if (h > 185 && h <= 255) out = lut(Math.min(1, lum * 1.06), CYAN_RAMP); // blues -> ice
    else { out = [r, g, b]; }                                  // reds/warm stay semantic
    // opacity comes from the source token: opaque surfaces stay opaque so text
    // keeps full contrast; translucent tokens keep their own alpha.
    let res = toHex(out);
    if (a < 0.999) res = 'rgba(' + out.join(', ') + ', ' + (Math.round(a * 1000) / 1000) + ')';
    return res;
  }

  // ---------- collect variable declarations actually in effect ----------
  const html = document.documentElement, body = document.body;
  const decls = new Map(); // name -> raw value, later wins
  function matches(el, selectorText) {
    try { return selectorText.split(',').some(s => el.matches(s.trim())); } catch (e) { return false; }
  }
  function walk(rules) {
    for (const r of rules) {
      if (r.type === 4) { // @media
        let ok = true;
        try { ok = window.matchMedia(r.conditionText).matches; } catch (e) { ok = true; }
        if (ok) walk(r.cssRules);
        continue;
      }
      if (r.type !== 1) continue;
      if (!matches(html, r.selectorText) && !matches(body, r.selectorText) && !matches(document.querySelector('.two') || body, r.selectorText)) continue;
      for (const p of r.style) {
        if (p.startsWith('--')) decls.set(p, r.style.getPropertyValue(p).trim());
      }
    }
  }
  for (const sheet of document.styleSheets) {
    let rules; try { rules = sheet.cssRules; } catch (e) { continue; }
    if (rules) walk(rules);
  }

  const cache = new Map();
  function resolve(name, depth) {
    depth = depth || 0;
    if (cache.has(name)) return cache.get(name);
    if (depth > 12) return null;
    const raw = decls.get(name);
    if (!raw) return null;
    let v = raw.trim();
    let guard = 0;
    while (/var\(/.test(v) && guard++ < 12) {
      v = v.replace(/var\(\s*(--[A-Za-z0-9_-]+)\s*(?:,\s*([^)]*))?\)/g, (m, ref, fb) => {
        const rv = resolve(ref, depth + 1);
        return rv != null ? rv : (fb != null ? fb.trim() : m);
      });
    }
    cache.set(name, v);
    return v;
  }

  const out = [];
  let mapped = 0;
  for (const [name, raw] of decls) {
    const v = resolve(name);
    if (v == null) continue;
    const c = parseColor(v);
    if (!c) continue;
    const nv = reiColor(c);
    out.push('  ' + name + ': ' + nv + ' !important;');
    mapped++;
  }

  // radii -> straight surfaces
  const radii = [];
  for (const name of decls.keys()) {
    if (/corner-radius|border-radius/i.test(name) && !/avatar|photo|status|ring|pill|chip/i.test(name)) {
      radii.push('  ' + name + ': 2px !important;');
    }
  }

  const css = []
    .concat(['/* REI ICE :: WhatsApp Web token remap (generated ' + new Date().toISOString().slice(0, 10) + ') */',
      ':root, html, body, body.dark, .dark {', out.join('\n'), '}'])
    .concat([':root, html, body, body.dark, .dark {', radii.join('\n'), '}'])
    .join('\n');

  return JSON.stringify({ css, mapped, radii: radii.length, vars: decls.size });
})()
