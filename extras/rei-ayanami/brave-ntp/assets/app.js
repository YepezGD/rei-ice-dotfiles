/* ============================================================
   REI // ICE — New Tab logic
   ============================================================ */
(() => {
  "use strict";

  const $ = (sel, root = document) => root.querySelector(sel);
  const pad = (n) => String(n).padStart(2, "0");

  const LS_LINKS = "rei-ntp-links-v1";
  const LS_ACCENT = "rei-ntp-accent-v1";
  const LS_BG = "rei-ntp-bg-v1";

  const BG_ORDER = ["city", "ice", "close"];
  const BG_LABEL = { ice: "ICE", close: "CLOSE", city: "CITY" };
  const DEFAULT_BG = "city";

  const DEFAULT_LINKS = [
    { label: "YouTube", url: "https://www.youtube.com" },
    { label: "GitHub", url: "https://github.com" },
    { label: "Steam", url: "https://store.steampowered.com" },
    { label: "Discord", url: "https://discord.com/app" },
    { label: "Reddit", url: "https://www.reddit.com" },
    { label: "X", url: "https://x.com" },
    { label: "Twitch", url: "https://www.twitch.tv" },
    { label: "Gmail", url: "https://mail.google.com" }
  ];

  const html = document.documentElement;
  const bgEl = $("#bg");
  const input = $("#searchInput");
  const form = $("#searchForm");
  const linksEl = $("#links");
  const help = $("#help");
  const editor = $("#editor");
  const rowsEl = $("#editorRows");

  /* ---------------- storage ---------------- */
  function readLS(key, fallback) {
    try {
      const raw = localStorage.getItem(key);
      return raw === null ? fallback : raw;
    } catch {
      return fallback;
    }
  }
  function writeLS(key, value) {
    try {
      localStorage.setItem(key, value);
    } catch {
      /* almacenamiento no disponible */
    }
  }

  /* ---------------- enlaces ---------------- */
  function sanitizeList(list) {
    if (!Array.isArray(list)) return null;
    const clean = list
      .filter((x) => x && typeof x.label === "string" && typeof x.url === "string")
      .map((x) => ({ label: x.label.trim().slice(0, 28), url: x.url.trim() }))
      .filter((x) => x.label && x.url)
      .slice(0, 8);
    return clean.length ? clean : null;
  }

  function loadLinks() {
    const raw = readLS(LS_LINKS, "");
    if (raw) {
      try {
        const parsed = sanitizeList(JSON.parse(raw));
        if (parsed) return parsed;
      } catch {
        /* ignorar JSON inválido */
      }
    }
    return DEFAULT_LINKS.map((x) => ({ ...x }));
  }

  let links = loadLinks();

  function hostOf(url) {
    try {
      const u = new URL(/^[a-z][a-z0-9+.-]*:\/\//i.test(url) ? url : "https://" + url);
      return u.hostname.replace(/^www\./, "");
    } catch {
      return url.replace(/^https?:\/\//, "").split("/")[0];
    }
  }

  function renderLinks() {
    linksEl.textContent = "";
    links.forEach((item, i) => {
      const a = document.createElement("a");
      a.className = "link";
      a.href = item.url;
      a.rel = "noopener";
      a.style.setProperty("--i", String(i));

      const num = document.createElement("span");
      num.className = "num";
      num.textContent = String(i + 1);

      const arrow = document.createElement("span");
      arrow.className = "arrow";
      arrow.textContent = "↗";

      const label = document.createElement("span");
      label.className = "label";
      label.textContent = item.label;

      const host = document.createElement("span");
      host.className = "host";
      host.textContent = hostOf(item.url);

      a.append(arrow, num, label, host);
      linksEl.append(a);
    });
  }

  /* ---------------- apariencia ---------------- */
  function applyAccent(accent, persist) {
    const value = accent === "red" ? "red" : "ice";
    html.dataset.accent = value;
    $("#accentLabel").textContent = value === "red" ? "CRIMSON" : "ICE";
    if (persist) writeLS(LS_ACCENT, value);
  }

  function toggleAccent() {
    applyAccent(html.dataset.accent === "red" ? "ice" : "red", true);
  }

  let bgTimer = 0;
  function applyBg(bg, persist) {
    const value = BG_ORDER.includes(bg) ? bg : DEFAULT_BG;
    bgEl.classList.add("switching");
    clearTimeout(bgTimer);
    bgTimer = window.setTimeout(() => {
      html.dataset.bg = value;
      $("#bgLabel").textContent = BG_LABEL[value];
      bgEl.classList.remove("switching");
    }, 170);
    if (persist) writeLS(LS_BG, value);
  }

  function cycleBg() {
    const next = BG_ORDER[(BG_ORDER.indexOf(html.dataset.bg) + 1) % BG_ORDER.length];
    applyBg(next, true);
  }

  function initAppearance() {
    const savedAccent = readLS(LS_ACCENT, "ice");
    const savedBg = readLS(LS_BG, DEFAULT_BG);
    applyAccent(savedAccent, false);
    html.dataset.bg = BG_ORDER.includes(savedBg) ? savedBg : DEFAULT_BG;
    $("#bgLabel").textContent = BG_LABEL[html.dataset.bg];
  }

  /* ---------------- reloj ---------------- */
  const DAYS = ["DOMINGO", "LUNES", "MARTES", "MIÉRCOLES", "JUEVES", "VIERNES", "SÁBADO"];
  const MONTHS = ["ENE", "FEB", "MAR", "ABR", "MAY", "JUN", "JUL", "AGO", "SEP", "OCT", "NOV", "DIC"];

  function isoWeek(d) {
    const date = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
    const dayNum = date.getUTCDay() || 7;
    date.setUTCDate(date.getUTCDate() + 4 - dayNum);
    const yearStart = new Date(Date.UTC(date.getUTCFullYear(), 0, 1));
    return Math.ceil(((date - yearStart) / 86400000 + 1) / 7);
  }

  function tzLabel(d) {
    const off = -d.getTimezoneOffset();
    const sign = off >= 0 ? "+" : "-";
    const abs = Math.abs(off);
    return `UTC${sign}${pad(Math.floor(abs / 60))}:${pad(abs % 60)}`;
  }

  const started = performance.now();

  function tick() {
    const d = new Date();
    $("#hh").textContent = pad(d.getHours());
    $("#mm").textContent = pad(d.getMinutes());
    $("#ss").textContent = pad(d.getSeconds());

    $("#date").textContent = `${DAYS[d.getDay()]} · ${pad(d.getDate())} ${MONTHS[d.getMonth()]} ${d.getFullYear()}`;
    $("#week").textContent = `SEMANA ${isoWeek(d)}`;
    $("#tz").textContent = tzLabel(d);

    const elapsed = Math.floor((performance.now() - started) / 1000);
    const h = Math.floor(elapsed / 3600);
    const m = Math.floor((elapsed % 3600) / 60);
    const s = elapsed % 60;
    $("#session").textContent = `${pad(h)}:${pad(m)}:${pad(s)}`;
  }

  /* ---------------- búsqueda ---------------- */
  function looksLikeUrl(q) {
    if (/\s/.test(q)) return false;
    if (/^[a-z][a-z0-9+.-]*:\/\//i.test(q)) return true;
    if (/^localhost(:\d+)?(\/|$)/i.test(q)) return true;
    return /^[\w-]+(\.[\w-]+)+(:\d+)?(\/\S*)?$/.test(q);
  }

  function go(query) {
    const q = query.trim();
    if (!q) {
      input.focus();
      return;
    }
    if (looksLikeUrl(q)) {
      const url = /^[a-z][a-z0-9+.-]*:\/\//i.test(q) || /^localhost/i.test(q)
        ? q
        : "https://" + q;
      window.location.assign(url);
      return;
    }
    window.location.assign("https://www.google.com/search?q=" + encodeURIComponent(q));
  }

  form.addEventListener("submit", (e) => {
    e.preventDefault();
    go(input.value);
  });

  /* ---------------- overlays ---------------- */
  let lastFocus = null;

  function openOverlay(el) {
    lastFocus = document.activeElement;
    el.hidden = false;
    const focusable = el.querySelector("input, button");
    if (focusable) focusable.focus();
  }

  function closeOverlay(el) {
    el.hidden = true;
    if (lastFocus && typeof lastFocus.focus === "function") lastFocus.focus();
  }

  function closeAll() {
    if (!help.hidden) closeOverlay(help);
    if (!editor.hidden) closeOverlay(editor);
  }

  help.addEventListener("click", (e) => {
    if (e.target === help || e.target.hasAttribute("data-close")) closeOverlay(help);
  });
  editor.addEventListener("click", (e) => {
    if (e.target === editor || e.target.hasAttribute("data-close")) closeOverlay(editor);
  });

  /* ---------------- editor ---------------- */
  let draft = [];

  function renderEditor() {
    rowsEl.textContent = "";
    draft.forEach((item, i) => {
      const row = document.createElement("div");
      row.className = "edit-row";

      const label = document.createElement("input");
      label.type = "text";
      label.placeholder = "Nombre";
      label.value = item.label;
      label.maxLength = 28;
      label.setAttribute("aria-label", "Nombre del acceso " + (i + 1));
      label.addEventListener("input", () => { draft[i].label = label.value; });

      const url = document.createElement("input");
      url.type = "text";
      url.placeholder = "https://…";
      url.value = item.url;
      url.setAttribute("aria-label", "URL del acceso " + (i + 1));
      url.addEventListener("input", () => { draft[i].url = url.value; });

      const rm = document.createElement("button");
      rm.type = "button";
      rm.className = "rm";
      rm.textContent = "✕";
      rm.title = "Quitar";
      rm.addEventListener("click", () => {
        draft.splice(i, 1);
        renderEditor();
      });

      row.append(label, url, rm);
      rowsEl.append(row);
    });
    $("#addRow").disabled = draft.length >= 8;
  }

  function openEditor() {
    draft = links.map((x) => ({ ...x }));
    renderEditor();
    openOverlay(editor);
  }

  $("#addRow").addEventListener("click", () => {
    if (draft.length >= 8) return;
    draft.push({ label: "", url: "" });
    renderEditor();
    const inputs = rowsEl.querySelectorAll("input");
    if (inputs.length) inputs[inputs.length - 2].focus();
  });

  $("#resetLinks").addEventListener("click", () => {
    draft = DEFAULT_LINKS.map((x) => ({ ...x }));
    renderEditor();
  });

  $("#cancelEdit").addEventListener("click", () => closeOverlay(editor));

  $("#saveEdit").addEventListener("click", () => {
    const clean = sanitizeList(draft) || DEFAULT_LINKS.map((x) => ({ ...x }));
    links = clean;
    writeLS(LS_LINKS, JSON.stringify(links));
    renderLinks();
    closeOverlay(editor);
  });

  /* ---------------- botones ---------------- */
  $("#accentBtn").addEventListener("click", toggleAccent);
  $("#bgBtn").addEventListener("click", cycleBg);
  $("#helpBtn").addEventListener("click", () => openOverlay(help));

  /* ---------------- teclado ---------------- */
  document.addEventListener("keydown", (e) => {
    const overlayOpen = !help.hidden || !editor.hidden;
    const ae = document.activeElement;
    const inField =
      ae && (ae.tagName === "INPUT" || ae.tagName === "TEXTAREA" || ae.isContentEditable);

    if (e.key === "Escape") {
      if (overlayOpen) {
        closeAll();
      } else if (inField) {
        ae.blur();
      }
      return;
    }

    if (overlayOpen) return;
    if (e.ctrlKey || e.metaKey || e.altKey) return;

    if (e.key === "/") {
      if (!inField) {
        e.preventDefault();
        input.focus();
      }
      return;
    }

    if (inField) return;

    if (/^[1-8]$/.test(e.key)) {
      const item = links[Number(e.key) - 1];
      if (item) {
        e.preventDefault();
        window.location.assign(item.url);
      }
      return;
    }

    const k = e.key.toLowerCase();
    if (k === "t") {
      e.preventDefault();
      toggleAccent();
      return;
    }
    if (k === "b") {
      e.preventDefault();
      cycleBg();
      return;
    }
    if (k === "e") {
      e.preventDefault();
      openEditor();
      return;
    }
    if (e.key === "?") {
      e.preventDefault();
      openOverlay(help);
      return;
    }

    if (e.key.length === 1 && e.key !== " ") {
      input.focus();
      input.value = e.key;
      e.preventDefault();
    }
  });

  /* ---------------- init ---------------- */
  initAppearance();
  renderLinks();
  tick();
  window.setInterval(tick, 1000);
})();
