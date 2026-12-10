/* ============================================================
   指点一下 · 交互原型
   两个页面：首页 / 通话。一个 App，两个角色。
   画面、语音、网络均为模拟，只用来确认页面与手感。
   ============================================================ */
(() => {
  "use strict";

  if (new URLSearchParams(location.search).has("embed")) {
    document.body.classList.add("embed");
  }

  const $  = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));
  const clamp01 = v => Math.min(1, Math.max(0, v));

  function fitEmbeddedStage() {
    if (!document.body.classList.contains("embed")) return;
    const layout = $(".layout");
    const stage = $(".stage");
    if (!layout || !stage) return;

    const availableWidth = layout.clientWidth;
    const availableHeight = window.innerHeight - 54;
    const stageWidth = stage.offsetWidth;
    const stageHeight = stage.offsetHeight;
    if (!stageWidth || !stageHeight) return;

    const scale = Math.min(0.84, availableWidth / stageWidth, availableHeight / stageHeight);
    stage.style.setProperty("--embed-scale", Math.max(0.55, scale).toFixed(4));
    layout.style.height = `${Math.ceil(stageHeight * Math.max(0.55, scale) + 18)}px`;
  }

  if (document.body.classList.contains("embed")) {
    requestAnimationFrame(fitEmbeddedStage);
    window.addEventListener("load", fitEmbeddedStage);
    window.addEventListener("resize", fitEmbeddedStage);
  }

  /* ---------------- 模拟「她正在用的 App」 ---------------- */

  const STATUS = `<div class="statusbar"><span class="sb-time">10:24</span><span class="sb-icons"><span class="sb-signal"><i></i><i></i><i></i><i></i></span><svg class="sb-wifi" viewBox="0 0 15 11" fill="none" aria-hidden="true"><path d="M1.2 3.6C5.2.2 9.8.2 13.8 3.6" stroke="currentColor" stroke-width="1.4" stroke-linecap="round"/><path d="M3.6 6.1c2.3-1.8 5.5-1.8 7.8 0" stroke="currentColor" stroke-width="1.4" stroke-linecap="round"/><circle cx="7.5" cy="9.1" r="1.2" fill="currentColor"/></svg><span class="sb-battery"></span></span></div>`;

  const CHEV = `<svg viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="m9 6 6 6-6 6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>`;
  const BACK = `<svg viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="m14 6-6 6 6 6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>`;

  const CHECK = `<svg viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>`;

  const MOCK_STATE = { level: 1, font: "normal" };
  const FONT_SIZES = { small: 14, normal: 17, large: 21, xlarge: 26 };
  const FONT_LABELS = { small: "小", normal: "标准", large: "大", xlarge: "超大" };

  function mockRow(label, opts = {}) {
    const attrs = [];
    if (opts.nav) attrs.push(`data-nav="${opts.nav}"`);
    const classes = ["mock-row"];
    if (opts.target) classes.push("target");
    const value = opts.value ? `<span class="row-value">${opts.value}</span>` : "";
    return `<div class="${classes.join(" ")}" ${attrs.join(" ")}><span class="row-label">${label}</span>${value}${CHEV}</div>`;
  }

  function fontRow(key) {
    const selected = MOCK_STATE.font === key;
    return `<div class="mock-row font-row${selected ? " is-selected" : ""}${key === "large" ? " target" : ""}" data-font="${key}">
      <span class="row-label">${FONT_LABELS[key]}</span>
      <span class="row-check">${selected ? CHECK : ""}</span>
    </div>`;
  }

  function mockHTML() {
    const level = MOCK_STATE.level;
    const fontPx = FONT_SIZES[MOCK_STATE.font];
    const fontLabel = FONT_LABELS[MOCK_STATE.font];

    if (level === 2) {
      return `
      <div class="mock">
        ${STATUS}
        <div class="mock-head"><button class="mock-back" type="button" data-back="1" aria-label="返回">${BACK}</button><span>通用</span></div>
        <div class="mock-card">
          ${mockRow("字体大小", { nav: 3, target: true, value: fontLabel })}
          ${mockRow("深色模式", { value: "跟随系统" })}
          ${mockRow("多语言")}
          ${mockRow("日期与时间")}
          ${mockRow("键盘")}
          ${mockRow("存储空间")}
        </div>
        <div class="mock-group">更多</div>
        <div class="mock-card">
          ${mockRow("重置设置")}
        </div>
        <div class="mock-foot">版本 1.0.0</div>
        <div class="mock-home"><i></i></div>
      </div>`;
    }

    if (level === 3) {
      return `
      <div class="mock">
        ${STATUS}
        <div class="mock-head"><button class="mock-back" type="button" data-back="2" aria-label="返回">${BACK}</button><span>字体大小</span></div>
        <div class="font-preview-card">
          <div class="font-preview" style="font-size:${fontPx}px">今天的天气很好</div>
          <div class="font-preview-caption">预览</div>
        </div>
        <div class="mock-card">
          ${fontRow("small")}
          ${fontRow("normal")}
          ${fontRow("large")}
          ${fontRow("xlarge")}
        </div>
        <div class="mock-foot">字体大小会应用到整个 App</div>
        <div class="mock-home"><i></i></div>
      </div>`;
    }

    return `
    <div class="mock">
      ${STATUS}
      <div class="mock-head"><span>设置</span></div>
      <div class="mock-card">
        ${mockRow("账号与安全")}
        ${mockRow("关怀模式")}
        ${mockRow("新消息通知")}
        ${mockRow("隐私")}
        ${mockRow("通用", { nav: 2, target: true })}
        ${mockRow("帮助与反馈")}
        ${mockRow("关于")}
      </div>
      <div class="mock-group">更多</div>
      <div class="mock-card">
        ${mockRow("切换账号")}
        ${mockRow("退出登录")}
      </div>
      <div class="mock-foot">版本 1.0.0</div>
      <div class="mock-home"><i></i></div>
    </div>`;
  }

  /* ---------------- 两台手机 ---------------- */

  const elA = $('.device-wrap[data-phone="a"]');
  const elB = $('.device-wrap[data-phone="b"]');

  const A = { key: "a", el: elA, app: $(".app", elA), screens: {}, id: null, toastTimer: null };
  const B = { key: "b", el: elB, app: $(".app", elB), screens: {}, digits: "", busy: false, errorSerial: 0, toastTimer: null };

  $$(".scr", elA).forEach(s => { A.screens[s.dataset.scr] = s; });
  $$(".scr", elB).forEach(s => { B.screens[s.dataset.scr] = s; });

  /* 模拟她的屏幕：同一个页面，在两端各渲染一份 */
  function renderMock(target, withEnter = true) {
    const root = target === "a" ? elA : elB;
    const host = $(".scr-call .mock-host", root);
    if (!host) return;
    host.innerHTML = mockHTML();
    const mock = host.querySelector(".mock");
    if (mock && withEnter) {
      mock.classList.remove("is-entering");
      void mock.offsetWidth;
      mock.classList.add("is-entering");
    }
  }

  renderMock("a", false);
  renderMock("b", false);

  function openMockLevel(level) {
    if (!state.connected) return;
    MOCK_STATE.level = level;
    renderMock("a");
    setTimeout(() => { if (state.connected) renderMock("b"); }, 260);
  }

  function chooseFont(key) {
    if (!state.connected) return;
    MOCK_STATE.font = key;
    renderMock("a");
    setTimeout(() => { if (state.connected) renderMock("b"); }, 220);
  }

  const state = {
    connected: false,
    scene: new URLSearchParams(location.search).get("scene") || "home",
    hintTimer: null,
  };

  /* ---------------- 小工具 ---------------- */

  function show(phone, name) {
    Object.keys(phone.screens).forEach(k => {
      phone.screens[k].classList.toggle("is-on", k === name);
    });
    if (name === "home") {
      closeSheet(phone, "perm");
      closeDialog(phone, "capture");
    }
    if (name !== "call") closeSheet(phone, "confirm");
  }

  function setStep(n) {
    $$(".step").forEach(el => {
      const k = Number(el.dataset.step);
      el.classList.toggle("is-active", k === n);
      el.classList.toggle("is-done", k < n);
    });
  }

  function toast(phone, text, ms = 2000) {
    const el = $(".toast", phone.el);
    el.textContent = text;
    el.classList.add("is-on");
    clearTimeout(phone.toastTimer);
    phone.toastTimer = setTimeout(() => el.classList.remove("is-on"), ms);
  }

  function openSheet(phone, name) {
    const bd = $(`.backdrop[data-open="${name}"]`, phone.el);
    const sh = $(`.sheet[data-sheet="${name}"]`, phone.el);
    if (bd) bd.classList.add("is-on");
    if (sh) sh.classList.add("is-on");
  }
  function closeSheet(phone, name) {
    const bd = $(`.backdrop[data-open="${name}"]`, phone.el);
    const sh = $(`.sheet[data-sheet="${name}"]`, phone.el);
    if (bd) bd.classList.remove("is-on");
    if (sh) sh.classList.remove("is-on");
  }
  function openDialog(phone, name) {
    const bd = $(`.sys-backdrop[data-open="${name}"]`, phone.el);
    const dg = $(`.sys-dialog[data-dialog="${name}"]`, phone.el);
    if (bd) bd.classList.add("is-on");
    if (dg) dg.classList.add("is-on");
  }
  function closeDialog(phone, name) {
    const bd = $(`.sys-backdrop[data-open="${name}"]`, phone.el);
    const dg = $(`.sys-dialog[data-dialog="${name}"]`, phone.el);
    if (bd) bd.classList.remove("is-on");
    if (dg) dg.classList.remove("is-on");
  }

  function newId() {
    return String(Math.floor(100000 + Math.random() * 900000));
  }
  function renderId(id) {
    const groups = $("[data-id-digits]", A.el).children;
    groups[0].textContent = id.slice(0, 3);
    groups[1].textContent = id.slice(3);
  }

  async function writeClipboard(text) {
    if (navigator.clipboard && window.isSecureContext) {
      return navigator.clipboard.writeText(text);
    }
    return new Promise((resolve, reject) => {
      const ta = document.createElement("textarea");
      ta.value = text;
      ta.setAttribute("readonly", "");
      ta.style.position = "fixed";
      ta.style.top = "-1000px";
      document.body.appendChild(ta);
      ta.select();
      try { document.execCommand("copy"); resolve(); }
      catch (err) { reject(err); }
      finally { ta.remove(); }
    });
  }

  /* ---------------- 批注画布 ---------------- */

  const CSS_W = 390;
  const CSS_H = 844;
  const STROKE_COLOR = "#ff4d2e";
  const STROKE_W = 7;
  const TTL = 3000;

  class Board {
    constructor(canvas, opts = {}) {
      this.canvas = canvas;
      this.ctx = canvas.getContext("2d");
      this.marks = [];
      this.opts = opts;
      this.uid = 0;
      this.down = null;
      this.dpr = Math.min(2, window.devicePixelRatio || 1);
      canvas.width = Math.round(CSS_W * this.dpr);
      canvas.height = Math.round(CSS_H * this.dpr);
      this.ctx.setTransform(this.dpr, 0, 0, this.dpr, 0, 0);
      if (opts.interactive) this.bind();
      this.loop = this.loop.bind(this);
      requestAnimationFrame(this.loop);
    }

    pos(e) {
      const r = this.canvas.getBoundingClientRect();
      if (!r.width || !r.height) return [0, 0];
      return [clamp01((e.clientX - r.left) / r.width), clamp01((e.clientY - r.top) / r.height)];
    }

    addMark(mark) { this.marks.push(mark); }
    append(id, points) {
      const m = this.marks.find(x => x.id === id);
      if (m && m.points) {
        m.points.push(...points);
        m.updatedAt = performance.now();
      }
    }
    addPoint(point) { this.marks.push(point); }
    clear() { this.marks.length = 0; }

    bind() {
      const c = this.canvas;

      c.addEventListener("pointerdown", e => {
        if (!state.connected) return;
        e.preventDefault();
        c.setPointerCapture(e.pointerId);
        this.down = { p: this.pos(e), moved: false, mark: null };
      });

      c.addEventListener("pointermove", e => {
        if (!this.down || !state.connected) return;
        const p = this.pos(e);
        const dx = (p[0] - this.down.p[0]) * CSS_W;
        const dy = (p[1] - this.down.p[1]) * CSS_H;

        if (!this.down.moved && Math.hypot(dx, dy) > 3) {
          this.down.moved = true;
          const mark = {
            id: "s" + (++this.uid) + "-" + Date.now(),
            type: "stroke",
            points: [this.down.p.slice(), p.slice()],
            width: STROKE_W,
            createdAt: performance.now(),
            ttl: TTL,
          };
          this.down.mark = mark;
          this.addMark(mark);
          if (this.opts.onStart) this.opts.onStart(this.clone(mark));
        } else if (this.down.moved && this.down.mark) {
          this.down.mark.points.push(p.slice());
          this.down.mark.updatedAt = performance.now();
          if (this.opts.onPoints) this.opts.onPoints(this.down.mark.id, [p.slice()]);
        }
      });

      const end = () => {
        if (!this.down) return;
        if (this.down.moved && this.down.mark) {
          this.down.mark.updatedAt = performance.now();
        }
        if (!this.down.moved) {
          const [x, y] = this.down.p;
          const point = {
            id: "p" + (++this.uid) + "-" + Date.now(),
            type: "point",
            x, y,
            createdAt: performance.now(),
            ttl: TTL,
          };
          this.addMark(point);
          if (this.opts.onPoint) this.opts.onPoint({ id: point.id, x, y });
        }
        this.down = null;
      };
      c.addEventListener("pointerup", end);
      c.addEventListener("pointercancel", end);
    }

    clone(mark) {
      return {
        id: mark.id,
        type: mark.type,
        points: mark.points.map(p => p.slice()),
        width: mark.width,
      };
    }

    loop() {
      const now = performance.now();
      const ctx = this.ctx;
      ctx.clearRect(0, 0, CSS_W, CSS_H);

      for (let i = this.marks.length - 1; i >= 0; i--) {
        const m = this.marks[i];
        const ttl = m.ttl || TTL;
        const age = now - (m.updatedAt || m.createdAt);
        if (age > ttl) { this.marks.splice(i, 1); continue; }

        let alpha = 1;
        const fadeStart = ttl - 650;
        if (age > fadeStart) alpha = Math.max(0, 1 - (age - fadeStart) / 650);

        if (m.type === "point") this.drawPoint(m, age, alpha);
        else this.drawStroke(m, alpha);
      }
      requestAnimationFrame(this.loop);
    }

    drawStroke(m, alpha) {
      const ctx = this.ctx;
      const pts = m.points;
      if (!pts || !pts.length) return;
      const w = m.width || STROKE_W;

      ctx.save();
      ctx.globalAlpha = alpha;
      ctx.lineCap = "round";
      ctx.lineJoin = "round";

      if (pts.length === 1) {
        const x = pts[0][0] * CSS_W;
        const y = pts[0][1] * CSS_H;
        ctx.beginPath(); ctx.arc(x, y, w * 0.9 + 1.5, 0, Math.PI * 2);
        ctx.fillStyle = "rgba(255,255,255,.92)"; ctx.fill();
        ctx.beginPath(); ctx.arc(x, y, w * 0.65, 0, Math.PI * 2);
        ctx.fillStyle = STROKE_COLOR; ctx.fill();
        ctx.restore();
        return;
      }

      const path = () => {
        ctx.beginPath();
        ctx.moveTo(pts[0][0] * CSS_W, pts[0][1] * CSS_H);
        for (let i = 1; i < pts.length; i++) {
          ctx.lineTo(pts[i][0] * CSS_W, pts[i][1] * CSS_H);
        }
      };

      path();
      ctx.strokeStyle = "rgba(255,255,255,.92)";
      ctx.lineWidth = w + 4;
      ctx.stroke();

      path();
      ctx.strokeStyle = STROKE_COLOR;
      ctx.lineWidth = w;
      ctx.stroke();

      ctx.restore();
    }

    drawPoint(m, age, alpha) {
      const ctx = this.ctx;
      const x = m.x * CSS_W;
      const y = m.y * CSS_H;
      const t = Math.min(1, age / 700);
      const ease = 1 - Math.pow(1 - t, 3);
      const r = 7 + 26 * ease;

      ctx.save();
      ctx.globalAlpha = alpha;

      ctx.beginPath(); ctx.arc(x, y, r, 0, Math.PI * 2);
      ctx.strokeStyle = "rgba(255,255,255,.88)";
      ctx.lineWidth = 6;
      ctx.stroke();

      ctx.beginPath(); ctx.arc(x, y, r, 0, Math.PI * 2);
      ctx.strokeStyle = STROKE_COLOR;
      ctx.lineWidth = 3;
      ctx.stroke();

      ctx.beginPath(); ctx.arc(x, y, 3.4, 0, Math.PI * 2);
      ctx.fillStyle = STROKE_COLOR;
      ctx.fill();

      ctx.restore();
    }
  }

  const boardA = new Board($('.anno[data-board="a"]', A.el), { interactive: false });

  const delayMirror = fn => setTimeout(() => { if (state.connected) fn(); }, 180);

  const boardB = new Board($('.anno[data-board="b"]', B.el), {
    interactive: true,
    onStart: mark => {
      delayMirror(() => boardA.addMark({
        id: mark.id,
        type: "stroke",
        points: mark.points.map(p => p.slice()),
        width: mark.width,
        createdAt: performance.now(),
        ttl: TTL,
      }));
    },
    onPoints: (id, points) => {
      delayMirror(() => boardA.append(id, points.map(p => p.slice())));
    },
    onPoint: point => {
      delayMirror(() => boardA.addPoint({
        id: point.id,
        type: "point",
        x: point.x,
        y: point.y,
        createdAt: performance.now(),
        ttl: TTL,
      }));
    },
  });

  /* ---------------- 流程 ---------------- */

  function learnerStart() {
    if (state.connected) return;
    A.id = null;
    show(A, "home");
    openSheet(A, "perm");
    setStep(1);
  }

  function captureStart() {
    closeDialog(A, "capture");
    A.id = newId();
    renderId(A.id);
    show(A, "id");
    setStep(2);
  }

  function idCancel() {
    A.id = null;
    show(A, "home");
    setStep(1);
  }

  function teacherStart() {
    if (state.connected) return;
    B.digits = "";
    B.busy = false;
    clearError();
    renderSlots();
    show(B, "keypad");
    setStep(3);
  }

  function goHomeB() {
    B.digits = "";
    B.busy = false;
    clearError();
    renderSlots();
    show(B, "home");
    setStep(A.id ? 2 : 1);
  }

  function renderSlots() {
    const slots = $$(".slot", B.el);
    slots.forEach((s, i) => {
      s.textContent = B.digits[i] || "";
      s.classList.toggle("is-focus", !B.busy && B.digits.length < 6 && i === B.digits.length);
    });
  }

  function clearError() {
    $("[data-kp-error]", B.el).textContent = "";
  }

  function keypadError(msg) {
    const err = $("[data-kp-error]", B.el);
    const slots = $("[data-slots]", B.el);
    err.textContent = msg;
    slots.classList.remove("is-error");
    void slots.offsetWidth;
    slots.classList.add("is-error");
    setTimeout(() => slots.classList.remove("is-error"), 460);

    const serial = ++B.errorSerial;
    setTimeout(() => {
      if (B.errorSerial !== serial || B.busy) return;
      B.digits = "";
      renderSlots();
    }, 620);
    setTimeout(() => {
      if (B.errorSerial !== serial || B.busy) return;
      err.textContent = "";
    }, 2400);
  }

  function pressKey(k) {
    if (B.busy) return;
    B.errorSerial++;
    clearError();

    if (k === "del") {
      B.digits = B.digits.slice(0, -1);
      renderSlots();
      return;
    }
    if (!/^\d$/.test(k)) return;
    if (B.digits.length >= 6) return;

    B.digits += k;
    renderSlots();

    if (B.digits.length === 6) {
      B.busy = true;
      renderSlots();
      setTimeout(attemptConnect, 80);
    }
  }

  function attemptConnect() {
    if (!A.id) {
      B.busy = false;
      renderSlots();
      keypadError("对方还没准备好，让对方先点「我不会」");
      return;
    }
    if (B.digits !== A.id) {
      B.busy = false;
      renderSlots();
      keypadError("数字不对，让对方再报一次");
      return;
    }

    $("[data-connecting]", B.el).classList.add("is-on");
    setStep(3);

    setTimeout(() => {
      $("[data-connecting]", B.el).classList.remove("is-on");
      B.busy = false;
      connect();
    }, 900);
  }

  function connect(opts = {}) {
    if (state.connected) return;
    state.connected = true;

    boardA.clear();
    boardB.clear();

    show(A, "call");
    show(B, "call");
    setStep(4);

    $(".call-hint", B.el).classList.remove("is-hidden");
    clearTimeout(state.hintTimer);
    if (!opts.silent) {
      toast(A, "家人已连上", 2200);
      state.hintTimer = setTimeout(() => {
        if (state.connected) $(".call-hint", B.el).classList.add("is-hidden");
      }, 8000);
    }
  }

  function endCall(who) {
    if (!state.connected) return;
    state.connected = false;
    clearTimeout(state.hintTimer);

    closeSheet(A, "confirm");
    boardA.clear();
    boardB.clear();

    const mic = $('[data-act="toggle-mic"]', B.el);
    mic.classList.remove("is-muted");
    mic.setAttribute("aria-pressed", "false");

    B.digits = "";
    B.busy = false;
    clearError();
    renderSlots();
    $("[data-connecting]", B.el).classList.remove("is-on");
    $(".call-hint", B.el).classList.remove("is-hidden");

    show(A, "home");
    show(B, "home");
    A.id = null;
    setStep(1);

    // 下一通从首页开始
    MOCK_STATE.level = 1;
    MOCK_STATE.font = "normal";
    renderMock("a", false);
    renderMock("b", false);

    toast(A, who === "teacher" ? "对方已结束" : "你已结束帮助", 2200);
    toast(B, who === "learner" ? "对方已结束" : "你已结束帮助", 2200);
  }

  async function copyId() {
    if (!A.id) return;
    try { await writeClipboard(A.id); } catch (err) { /* ignore */ }

    const btn = $('[data-act="copy-id"]', A.el);
    const label = $("[data-copy-label]", btn);
    btn.classList.add("is-done");
    label.textContent = "已复制";
    toast(A, "数字已复制，去微信发给家人", 2400);

    setTimeout(() => {
      btn.classList.remove("is-done");
      label.textContent = "复制数字";
    }, 1800);
  }

  function toggleMic() {
    const btn = $('[data-act="toggle-mic"]', B.el);
    const muted = btn.classList.toggle("is-muted");
    btn.setAttribute("aria-pressed", String(muted));
    toast(B, muted ? "麦克风已关闭" : "麦克风已开启", 1200);
  }

  /* ---------------- 演示场景 ---------------- */

  function seedCircle() {
    const host = $(".scr-call .mock-host", A.el);
    const label = host && host.querySelector(".mock-row.target .row-label");
    if (!host || !label) return;

    const hr = host.getBoundingClientRect();
    const lr = label.getBoundingClientRect();
    if (!hr.width || !hr.height) return;

    const cx = (lr.left + lr.width / 2 - hr.left) / hr.width;
    const cy = (lr.top + lr.height / 2 - hr.top) / hr.height;
    const rx = (lr.width / 2 + 26) / hr.width;
    const ry = (lr.height / 2 + 18) / hr.height;

    const pts = [];
    const N = 56;
    for (let i = 0; i <= N; i++) {
      const ang = (i / N) * Math.PI * 2 - 0.45;
      const wob = 1 + Math.sin(ang * 3 + 0.8) * 0.035 + Math.sin(ang * 5 + 2.3) * 0.012;
      pts.push([cx + Math.cos(ang) * rx * wob, cy + Math.sin(ang) * ry * wob]);
    }

    const now = performance.now();
    const mark = { id: "demo-circle", type: "stroke", points: pts, width: STROKE_W, createdAt: now, ttl: TTL };
    boardA.addMark({ ...mark, points: mark.points.map(p => p.slice()) });
    boardB.addMark({ ...mark, points: mark.points.map(p => p.slice()) });
  }

  function setupLearnerId(id) {
    A.id = id;
    renderId(id);
    show(A, "id");
  }

  function applyScene(scene) {
    switch (scene) {
      case "permission":
        show(A, "home");
        openSheet(A, "perm");
        setStep(1);
        break;
      case "capture":
        show(A, "home");
        openDialog(A, "capture");
        setStep(1);
        break;
      case "id":
        setupLearnerId("482913");
        setStep(2);
        break;
      case "keypad":
        setupLearnerId("482913");
        show(B, "keypad");
        renderSlots();
        setStep(3);
        break;
      case "call":
        setupLearnerId("482913");
        MOCK_STATE.level = 1;
        MOCK_STATE.font = "normal";
        renderMock("a", false);
        renderMock("b", false);
        connect({ silent: true });
        setStep(4);
        requestAnimationFrame(() => requestAnimationFrame(seedCircle));
        break;
      case "call2":
        setupLearnerId("482913");
        MOCK_STATE.level = 2;
        MOCK_STATE.font = "normal";
        renderMock("a", false);
        renderMock("b", false);
        connect({ silent: true });
        setStep(4);
        requestAnimationFrame(() => requestAnimationFrame(seedCircle));
        break;
      case "call3":
        setupLearnerId("482913");
        MOCK_STATE.level = 3;
        MOCK_STATE.font = "normal";
        renderMock("a", false);
        renderMock("b", false);
        connect({ silent: true });
        setStep(4);
        requestAnimationFrame(() => requestAnimationFrame(seedCircle));
        break;
      case "confirm":
        setupLearnerId("482913");
        MOCK_STATE.level = 1;
        MOCK_STATE.font = "normal";
        renderMock("a", false);
        renderMock("b", false);
        connect({ silent: true });
        setStep(4);
        requestAnimationFrame(() => requestAnimationFrame(() => {
          seedCircle();
          openSheet(A, "confirm");
        }));
        break;
      default:
        break;
    }
  }

  /* ---------------- 适配屏幕 ---------------- */

  function fit() {
    const stage = $(".stage");
    const wraps = $$(".device-wrap");
    const stacked = window.matchMedia("(max-width: 820px)").matches;
    let s;
    if (stacked) {
      s = Math.min(1, (Math.min(window.innerWidth - 36, 414)) / 414);
    } else {
      const avail = stage.clientWidth;
      const sW = (avail - 40) / (2 * 414);
      const sH = (window.innerHeight - 132) / 896;
      s = Math.min(1, Math.max(0.62, Math.min(sW, sH)));
    }
    wraps.forEach(w => { w.style.zoom = String(s); });
  }

  /* ---------------- 事件 ---------------- */

  // 她被教的那个页面可以点：设置 → 通用 → 字体大小
  document.addEventListener("click", e => {
    if (!state.connected) return;
    if (!A.screens.call.contains(e.target)) return;

    const back = e.target.closest(".mock-back");
    if (back) { openMockLevel(Number(back.dataset.back)); return; }

    const nav = e.target.closest(".mock-row[data-nav]");
    if (nav) { openMockLevel(Number(nav.dataset.nav)); return; }

    const font = e.target.closest(".mock-row[data-font]");
    if (font) { chooseFont(font.dataset.font); return; }
  });

  document.addEventListener("click", e => {
    const actEl = e.target.closest("[data-act]");
    if (actEl) {
      const act = actEl.dataset.act;
      switch (act) {
        case "reset": location.reload(); break;
        case "a-start": learnerStart(); break;
        case "a-wrong": toast(A, "演示里这台是妈妈的手机", 1600); break;
        case "b-start": teacherStart(); break;
        case "b-wrong": toast(B, "演示里这台是你的手机", 1600); break;
        case "perm-go": closeSheet(A, "perm"); openDialog(A, "capture"); break;
        case "perm-cancel": closeSheet(A, "perm"); setStep(1); break;
        case "capture-cancel": closeDialog(A, "capture"); setStep(1); break;
        case "capture-start": captureStart(); break;
        case "copy-id": copyId(); break;
        case "id-cancel": idCancel(); break;
        case "kp-back": goHomeB(); break;
        case "learner-end": openSheet(A, "confirm"); break;
        case "confirm-cancel": closeSheet(A, "confirm"); break;
        case "confirm-end": closeSheet(A, "confirm"); endCall("learner"); break;
        case "hangup": endCall("teacher"); break;
        case "toggle-mic": toggleMic(); break;
        default: break;
      }
      return;
    }

    const keyEl = e.target.closest("[data-key]");
    if (keyEl && B.screens.keypad.classList.contains("is-on")) {
      pressKey(keyEl.dataset.key);
    }
  });

  // 模拟系统弹窗里的单选：轻点可切换，只是演示
  document.addEventListener("click", e => {
    const opt = e.target.closest(".sys-opt");
    if (!opt) return;
    $$(".sys-opt", A.el).forEach(o => o.classList.toggle("is-selected", o === opt));
  });

  document.addEventListener("keydown", e => {
    if (!B.screens.keypad.classList.contains("is-on")) return;
    if (e.metaKey || e.ctrlKey || e.altKey) return;

    if (e.key === "Backspace") { e.preventDefault(); pressKey("del"); }
    else if (e.key === "Escape") { goHomeB(); }
    else if (/^\d$/.test(e.key)) { pressKey(e.key); }
  });

  window.addEventListener("resize", fit);

  /* ---------------- 启动 ---------------- */

  if (new URLSearchParams(location.search).get("noanim") === "1") {
    document.documentElement.classList.add("no-anim");
  }

  renderSlots();
  setStep(1);
  fit();
  requestAnimationFrame(fit);

  if (state.scene !== "home") {
    // 等字体与布局稳定后再布置场景
    requestAnimationFrame(() => applyScene(state.scene));
  }

})();
