// cybercore-zsh-extensions — catalog explorer, terminal hero, drawer.
// Vanilla JS; renders from window.EXTENSIONS (extensions.js).

const REPO = "https://github.com/cybercoretech/cybercore-zsh-extensions";
const exts = window.EXTENSIONS || [];

// ---------- data helpers ----------
const CATS = [...new Set(exts.map(e => e.category))].sort();
const esc = s => s.replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

// ---------- stats ----------
document.getElementById("ext-count").textContent = exts.length;
document.getElementById("stat-ext").textContent = exts.length;
document.getElementById("stat-cat").textContent = CATS.length;

// ---------- explorer tree ----------
const tree = document.getElementById("ext-tree");
const preview = document.getElementById("ext-preview");
const filter = document.getElementById("ext-filter");
const visibleCount = document.getElementById("ext-visible");
let selected = null;

function cmdOf(e) { return e.cmds && e.cmds[0] ? e.cmds[0] : ""; }

function renderTree() {
  tree.innerHTML = "";
  for (const cat of CATS) {
    const head = document.createElement("div");
    head.className = "tree-cat";
    head.textContent = cat;
    tree.appendChild(head);
    for (const e of exts.filter(x => x.category === cat)) {
      const b = document.createElement("button");
      b.className = "tree-item";
      b.type = "button";
      b.dataset.dir = e.dir;
      b.setAttribute("role", "treeitem");
      b.innerHTML = `<span>${esc(e.dir.replace(/^zsh-/, ""))}</span><span class="cmd">${esc(cmdOf(e))}</span>`;
      b.addEventListener("click", () => select(e.dir));
      tree.appendChild(b);
    }
  }
  applyFilter();
}

function applyFilter() {
  const q = filter.value.trim().toLowerCase();
  let shown = 0;
  for (const item of tree.querySelectorAll(".tree-item")) {
    const e = exts.find(x => x.dir === item.dataset.dir);
    const hay = (e.dir + " " + e.title + " " + e.desc + " " + e.cmds.join(" ")).toLowerCase();
    const ok = !q || hay.includes(q);
    item.hidden = !ok;
    if (ok) shown++;
    // hide empty category headers
    const catHead = item.previousElementSibling;
    if (catHead && catHead.classList.contains("tree-cat")) {
      // check if any visible sibling follows before next cat
      let n = item.nextElementSibling, any = ok;
      while (n && !n.classList.contains("tree-cat")) { if (!n.hidden) any = true; n = n.nextElementSibling; }
      catHead.hidden = !any;
    }
  }
  // simpler second pass for cat headers
  for (const h of tree.querySelectorAll(".tree-cat")) {
    let n = h.nextElementSibling, any = false;
    while (n && !n.classList.contains("tree-cat")) { if (!n.hidden) { any = true; break; } n = n.nextElementSibling; }
    h.hidden = !any;
  }
  visibleCount.textContent = q ? `${shown} shown` : "";
}
filter.addEventListener("input", applyFilter);

function select(dir) {
  selected = dir;
  for (const item of tree.querySelectorAll(".tree-item"))
    item.setAttribute("aria-selected", String(item.dataset.dir === dir));
  const e = exts.find(x => x.dir === dir);
  if (!e) return;
  const cmds = (e.cmds || []).filter(c => !c.includes(" ")).map(c => `<code>${esc(c)}</code>`).join("");
  preview.innerHTML = `
    <h3>${esc(e.dir)}</h3>
    <p class="p-cat">${esc(e.category)}${e.file ? ` · <code>${esc(e.file)}</code>` : ""}</p>
    <p class="p-desc">${esc(e.desc || "")}</p>
    ${cmds ? `<div class="p-cmds">${cmds}</div>` : ""}
    <div class="p-install">
      <span class="lbl">install</span>
      <div class="p-install-row">
        <code>cp extensions/${esc(e.dir)}/${esc(e.file || "")} ~/.zsh/
source ~/.zsh/${esc(e.file || "")}</code>
        <button class="copy btn btn-ghost btn-sm" type="button" data-copy-inline>copy</button>
      </div>
    </div>
    <p class="p-links"><a href="${REPO}/blob/main/extensions/${e.dir}/README.md" target="_blank" rel="noopener">README ↗<span class="sr"> (opens in a new tab)</span></a>
    · <a href="${REPO}/tree/main/extensions/${e.dir}" target="_blank" rel="noopener">files ↗<span class="sr"> (opens in a new tab)</span></a></p>`;
}

renderTree();
select(exts[0].dir);

// ---------- terminal hero ----------
const termLines = [
  { t: "$ source ~/.zsh/safe-delete/safe-delete.zsh", c: "p" },
  { t: "$ zsd rm ./old-build.tar", c: "" },
  { t: "  trashed → safe-delete/2026-11-28_2105/old-build.tar", c: "ok" },
  { t: "$ ctldr tar", c: "p" },
  { t: "  Create archive:   tar -czf out.tgz dir/", c: "dim" },
  { t: "  Extract:          tar -xzf in.tgz", c: "dim" },
  { t: "$ git status", c: "p" },
  { t: "  ! 3 modified files — ccr can walk the conflicts", c: "warn" },
];
const termBody = document.getElementById("term");
termBody.innerHTML = `<div class="term-bar"><i></i><i></i><i></i><span>zsh — cybercore-zsh-extensions</span></div><div class="term-lines"></div>`;
const linesEl = termBody.querySelector(".term-lines");

function typeLines() {
  if (matchMedia("(prefers-reduced-motion: reduce)").matches) {
    for (const l of termLines) {
      const s = document.createElement("span");
      s.className = "tl " + l.c;
      s.textContent = l.t;
      linesEl.appendChild(s);
    }
    return;
  }
  let i = 0;
  function next() {
    if (i >= termLines.length) {
      const caret = document.createElement("span");
      caret.className = "caret";
      linesEl.appendChild(caret);
      return;
    }
    const l = termLines[i++];
    const s = document.createElement("span");
    s.className = "tl " + l.c;
    linesEl.appendChild(s);
    let j = 0;
    const tick = setInterval(() => {
      s.textContent = l.t.slice(0, ++j);
      if (j >= l.t.length) { clearInterval(tick); setTimeout(next, l.t.startsWith("$") ? 350 : 120); }
    }, 18);
  }
  next();
}
typeLines();

// ---------- scramble headings ----------
const GLYPHS = "01<>/{}[]=;#$_";
function scramble(el) {
  if (matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  const text = el.textContent;
  let frame = 0;
  const total = 24;
  const iv = setInterval(() => {
    frame++;
    el.textContent = text.split("").map((ch, i) =>
      ch === " " ? " " : (i < frame * text.length / total ? ch : GLYPHS[Math.floor(Math.random() * GLYPHS.length)])
    ).join("");
    if (frame >= total) { el.textContent = text; clearInterval(iv); }
  }, 30);
}
const io = new IntersectionObserver(entries => {
  for (const en of entries) if (en.isIntersecting) { scramble(en.target); io.unobserve(en.target); }
}, { threshold: 0.4 });
document.querySelectorAll("[data-scramble]").forEach(h => io.observe(h));

// ---------- drawer ----------
const NAV = [
  ["what works today", "#whats", "stats"],
  ["the catalog", "#catalog", `${exts.length} extensions`],
  ["install", "#install", "one line each"],
  ["design notes", "#notes", "how it's built"],
  ["master docs", "https://cybercoretech.github.io/cybercore/docs.html", "cybercore"],
  ["github", REPO, "source"],
];
const drawer = document.getElementById("drawer");
const drawerBody = document.getElementById("drawer-body");
const scrim = document.querySelector(".scrim");
const burger = document.querySelector(".burger");
NAV.forEach(([label, href, hint]) => {
  const li = document.createElement("li");
  const a = document.createElement("a");
  a.href = href;
  if (href.startsWith("http")) { a.target = "_blank"; a.rel = "noopener"; }
  a.innerHTML = `<span>${label}</span><small>${hint}</small>`;
  li.appendChild(a);
  drawerBody.appendChild(li);
});
function setDrawer(open) {
  drawer.hidden = !open;
  scrim.hidden = !open;
  burger.setAttribute("aria-expanded", String(open));
  if (open) drawer.querySelector("a")?.focus();
}
burger.addEventListener("click", () => setDrawer(drawer.hidden));
document.querySelector(".drawer-close").addEventListener("click", () => setDrawer(false));
scrim.addEventListener("click", () => setDrawer(false));
document.addEventListener("keydown", e => { if (e.key === "Escape") setDrawer(false); });

// ---------- copy buttons ----------
document.querySelectorAll("[data-copy]").forEach(btn => {
  btn.addEventListener("click", async () => {
    const src = document.getElementById(btn.dataset.copy);
    try {
      await navigator.clipboard.writeText(src.textContent);
      const old = btn.textContent;
      btn.textContent = "copied";
      setTimeout(() => { btn.textContent = old; }, 1200);
    } catch { /* clipboard unavailable */ }
  });
});

// Inline copy buttons inside the (re-rendered) preview pane.
preview.addEventListener("click", async ev => {
  const btn = ev.target.closest("[data-copy-inline]");
  if (!btn) return;
  const code = btn.parentElement.querySelector("code");
  try {
    await navigator.clipboard.writeText(code.textContent);
    const old = btn.textContent;
    btn.textContent = "copied";
    setTimeout(() => { btn.textContent = old; }, 1200);
  } catch { /* clipboard unavailable */ }
});
