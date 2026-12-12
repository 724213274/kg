(function () {
  "use strict";

  const DATA = window.NOTE_MOCK;
  const root = document.getElementById("app-root");
  const stylePanel = document.getElementById("style-panel");
  const radiusControl = document.getElementById("radius-control");
  const radiusValue = document.getElementById("radius-value");
  const mediaSetting = document.getElementById("media-setting");
  const STORAGE_KEY = "note-mobile-prototype-v2";

  const THEMES = {
    paper: {
      chrome: "#182a30",
      chromeSoft: "#29424a",
      ink: "#182a30",
      inkSoft: "#29424a",
      paper: "#f3f5ef",
      surface: "#ffffff",
      muted: "#75817d",
      line: "#dfe4dd",
      accent: "#d96f59",
      accentSoft: "#f6e5df",
      sage: "#6f9a80",
      sageSoft: "#e4eee6",
      glow: "rgba(24,42,48,.12)",
    },
    night: {
      chrome: "#090f11",
      chromeSoft: "#182226",
      ink: "#e8eee9",
      inkSoft: "#c9d3ce",
      paper: "#0f1719",
      surface: "#182226",
      muted: "#8f9c98",
      line: "#2c393d",
      accent: "#ef8b73",
      accentSoft: "#3b2521",
      sage: "#8fb89d",
      sageSoft: "#213128",
      glow: "rgba(0,0,0,.32)",
    },
    tide: {
      chrome: "#153f4b",
      chromeSoft: "#29545f",
      ink: "#153f4b",
      inkSoft: "#29545f",
      paper: "#edf4f1",
      surface: "#ffffff",
      muted: "#6c817f",
      line: "#d9e5e1",
      accent: "#d69a44",
      accentSoft: "#f6ead8",
      sage: "#5e938b",
      sageSoft: "#deeeea",
      glow: "rgba(21,63,75,.14)",
    },
  };

  const ICONS = {
    search: '<circle cx="11" cy="11" r="6.5"></circle><path d="M16 16l4 4"></path>',
    plus: '<path d="M12 5v14M5 12h14"></path>',
    back: '<path d="M15 5l-7 7 7 7"></path>',
    clock: '<circle cx="12" cy="12" r="8"></circle><path d="M12 7.5V12l3 2"></path>',
    image: '<rect x="4" y="5" width="16" height="14" rx="2"></rect><circle cx="9" cy="10" r="1.5"></circle><path d="M5 17l4.2-4.2 3.3 3.3 2.3-2.3L19 18"></path>',
    video: '<rect x="4" y="5" width="16" height="14" rx="2"></rect><path d="M10 9l5 3-5 3z"></path>',
    note: '<path d="M6 4h12v16H6z"></path><path d="M9 8h6M9 12h6M9 16h4"></path>',
    user: '<circle cx="12" cy="8" r="3.5"></circle><path d="M5.5 20c.6-4 3-6 6.5-6s5.9 2 6.5 6"></path>',
    close: '<path d="M6 6l12 12M18 6L6 18"></path>',
    arrow: '<path d="M5 12h14M14 7l5 5-5 5"></path>',
    bookmark: '<path d="M7 4h10v16l-5-3-5 3z"></path>',
    check: '<path d="M5 12l4 4 10-10"></path>',
    trash: '<path d="M6 7h12M9 7V5h6v2M8 7l.7 13h6.6L16 7"></path>',
  };

  function icon(name, size = 20, strokeWidth = 1.8) {
    return `<svg width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${strokeWidth}" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${ICONS[name] || ""}</svg>`;
  }

  function escapeHtml(value) {
    return String(value)
      .replaceAll("&", "&amp;")
      .replaceAll("<", "&lt;")
      .replaceAll(">", "&gt;")
      .replaceAll('"', "&quot;")
      .replaceAll("'", "&#039;");
  }

  function readSavedState() {
    try {
      return JSON.parse(localStorage.getItem(STORAGE_KEY) || "null") || {};
    } catch (_) {
      return {};
    }
  }

  const saved = readSavedState();
  const state = {
    tab: "notes",
    view: "list",
    detailId: null,
    slide: 0,
    subject: "全部科目",
    status: "全部状态",
    filterOpen: "",
    query: "",
    searchOpen: false,
    uploadOpen: false,
    logoutOpen: false,
    upload: { title: "", content: "", subject: "行测", media: [], error: "" },
    notes: Array.isArray(saved.notes) && saved.notes.length ? saved.notes : DATA.notes.slice(),
    style: Object.assign(
      { theme: "paper", density: "comfortable", radius: 18, showMedia: true },
      saved.style || {}
    ),
    settings: Object.assign(
      { vibration: true, fullscreen: false, grey: false, themeIndex: 0 },
      saved.settings || {}
    ),
    toast: "",
  };

  function saveState() {
    try {
      localStorage.setItem(
        STORAGE_KEY,
        JSON.stringify({
          notes: state.notes,
          style: state.style,
          settings: state.settings,
        })
      );
    } catch (_) {
      // file:// environments can disable localStorage; the prototype still works.
    }
  }

  function selectedNote() {
    return state.notes.find((note) => note.id === state.detailId) || state.notes[0];
  }

  function showToast(message) {
    state.toast = message;
    render();
    window.clearTimeout(showToast.timer);
    showToast.timer = window.setTimeout(() => {
      state.toast = "";
      render();
    }, 2200);
  }

  function applyTheme() {
    const theme = THEMES[state.style.theme] || THEMES.paper;
    Object.entries(theme).forEach(([key, value]) => {
      root.style.setProperty(`--${key.replace(/[A-Z]/g, (m) => `-${m.toLowerCase()}`)}`, value);
    });
    root.className = `app-shell density-${state.style.density}`;
    root.style.setProperty("--card-radius", `${state.style.radius}px`);
  }

  function statusPill(status) {
    const published = status === "已发布";
    return `<span class="status-pill ${published ? "is-published" : "is-draft"}"><span class="status-dot"></span>${escapeHtml(status)}</span>`;
  }

  function bottomNav() {
    return `
      <nav class="bottom-nav" aria-label="主导航">
        <button type="button" data-action="tab" data-tab="notes" class="${state.tab === "notes" ? "is-active" : ""}">
          ${icon("note", 21)}
          <span>笔记</span>
        </button>
        <button type="button" data-action="tab" data-tab="mine" class="${state.tab === "mine" ? "is-active" : ""}">
          ${icon("user", 21)}
          <span>我的</span>
        </button>
      </nav>`;
  }

  function filteredNotes() {
    const query = state.query.trim().toLowerCase();
    return state.notes.filter((note) => {
      const subjectMatch = state.subject === "全部科目" || note.subject === state.subject;
      const statusMatch = state.status === "全部状态" || note.status === state.status;
      const haystack = `${note.title} ${note.summary} ${note.tag}`.toLowerCase();
      return subjectMatch && statusMatch && haystack.includes(query);
    });
  }

  function filterDock() {
    const showSubject = state.filterOpen === "subject";
    const showStatus = state.filterOpen === "status";
    const options = showSubject
      ? ["全部科目", "行测", "申论"]
      : ["全部状态", "已发布", "草稿"];
    const current = showSubject ? state.subject : state.status;
    return `
      <div class="filter-wrap">
        <div class="filter-dock">
          <button type="button" data-action="filter-menu" data-filter="subject">
            ${icon("note", 16)}
            <span>${escapeHtml(state.subject)}</span>
            <span class="chevron ${showSubject ? "up" : ""}">⌄</span>
          </button>
          <span class="filter-divider"></span>
          <button type="button" data-action="filter-menu" data-filter="status">
            ${icon("check", 16)}
            <span>${escapeHtml(state.status)}</span>
            <span class="chevron ${showStatus ? "up" : ""}">⌄</span>
          </button>
        </div>
        ${
          state.filterOpen
            ? `<div class="filter-popover" role="listbox">${options
                .map(
                  (option) => `
                    <button type="button" data-action="pick-filter" data-filter="${state.filterOpen}" data-value="${option}" class="${option === current ? "is-selected" : ""}">
                      <span>${option}</span>
                      ${option === current ? icon("check", 17) : ""}
                    </button>`
                )
                .join("")}</div>`
            : ""
        }
      </div>`;
  }

  function noteCard(note) {
    return `
      <button type="button" class="note-card tone-${note.tone}" data-action="open-note" data-note-id="${note.id}">
        <span class="card-index">${escapeHtml(note.id.slice(-2))}</span>
        <div class="note-card-head">
          <span class="subject-tag">${escapeHtml(note.subject)}</span>
          ${statusPill(note.status)}
        </div>
        <h2>${escapeHtml(note.title)}</h2>
        <p>${escapeHtml(note.summary)}</p>
        <div class="note-card-meta">
          ${
            state.style.showMedia
              ? `<span>${icon(note.mediaType === "视频" ? "video" : "image", 15)}${note.mediaCount} 个媒体</span>`
              : ""
          }
          <span>${icon("clock", 15)}${escapeHtml(note.date)}</span>
        </div>
        <span class="card-arrow">${icon("arrow", 16)}</span>
      </button>`;
  }

  function notesScreen() {
    const notes = filteredNotes();
    const published = state.notes.filter((note) => note.status === "已发布").length;
    const progress = Math.min(88, published * 22 + 20);
    return `
      <div class="notes-screen" data-screen-label="01 笔记列表">
        <header class="topbar">
          <div>
            <span class="date-kicker">12 月 12 日 · 今日记录</span>
            <h1>你今天又进步了一点点</h1>
          </div>
          <button type="button" class="icon-button" data-action="toggle-search" aria-label="搜索笔记">
            ${icon("search", 22)}
          </button>
        </header>
        ${
          state.searchOpen
            ? `<div class="search-panel">
                ${icon("search", 18)}
                <input id="search-input" value="${escapeHtml(state.query)}" placeholder="搜索标题、正文或标签">
                <button type="button" data-action="toggle-search" aria-label="关闭搜索">${icon("close", 18)}</button>
              </div>`
            : ""
        }
        <div class="screen-scroll">
          <div class="notes-content">
            <section class="progress-card">
              <div>
                <span class="progress-label">本周学习脉搏</span>
                <strong>${state.notes.length} 篇记录</strong>
                <p>${published} 篇已经沉淀为可再次调用的知识。</p>
              </div>
              <div class="progress-ring" style="--progress:${progress}%">
                <span>${progress}</span><small>%</small>
              </div>
            </section>
            ${filterDock()}
            <div class="list-heading">
              <div><span class="section-kicker">NOTE INDEX</span><h2>最近笔记</h2></div>
              <span>${notes.length} 条</span>
            </div>
            <div class="note-list">
              ${notes.length ? notes.map(noteCard).join("") : `
                <div class="empty-state">
                  ${icon("search", 30)}
                  <strong>没有找到符合条件的笔记</strong>
                  <p>换一个科目、状态或关键词再试。</p>
                </div>`}
            </div>
          </div>
        </div>
        <button type="button" class="fab-button" data-action="open-upload" aria-label="上传笔记">${icon("plus", 28, 2)}</button>
        ${bottomNav()}
      </div>`;
  }

  function mediaSlide(note, slide) {
    if (slide === 1) {
      return `<div class="media-slide media-quote"><span class="media-caption">摘录</span><blockquote>“先判断误差能否被选项吸收，再决定速度。”</blockquote><span class="quote-rule"></span></div>`;
    }
    if (slide === 2) {
      return `<div class="media-slide media-video"><div class="video-orbit orbit-one"></div><div class="video-orbit orbit-two"></div><button type="button" class="media-play" data-action="play-video" aria-label="播放视频"><span></span></button><div class="video-progress"><span></span></div></div>`;
    }
    return `<div class="media-slide media-art art-${note.tone}"><span class="media-grid"></span><span class="media-number">01</span><div class="media-art-copy"><small>${escapeHtml(note.subject)} · 学习札记</small><strong>${escapeHtml(note.tag)}</strong></div></div>`;
  }

  function detailScreen() {
    const note = selectedNote();
    const mediaCount = Math.max(1, state.style.showMedia ? Math.min(note.mediaCount, 3) : 1);
    const activeSlide = Math.min(state.slide, mediaCount - 1);
    return `
      <div class="detail-screen" data-screen-label="02 笔记详情">
        <header class="detail-topbar">
          <button type="button" class="icon-button" data-action="back-to-list" aria-label="返回">${icon("back", 23)}</button>
          <span>你今天又进步了一点点</span>
          <button type="button" class="icon-button" data-action="bookmark" aria-label="收藏">${icon("bookmark", 21)}</button>
        </header>
        <div class="detail-scroll">
          <div class="media-carousel">
            ${mediaSlide(note, activeSlide)}
            ${
              mediaCount > 1
                ? `<div class="media-dots">${Array.from({ length: mediaCount })
                    .map((_, index) => `<button type="button" data-action="slide" data-index="${index}" class="${activeSlide === index ? "is-active" : ""}" aria-label="查看第 ${index + 1} 张媒体"></button>`)
                    .join("")}</div>`
                : ""
            }
          </div>
          <article class="detail-copy">
            <div class="detail-meta"><span>${escapeHtml(note.subject)}</span><span>${escapeHtml(note.date)}</span></div>
            <h1>${escapeHtml(note.title)}</h1>
            <p class="detail-lead">${escapeHtml(note.summary)}</p>
            <div class="detail-body">
              <p>真正有效的记录，不是把材料再抄一遍，而是留下“我当时为什么这样判断”的证据。</p>
              <p>下次再遇到类似题目时，先找到这条记录，再决定是否需要重复练习。能被快速调用的经验，才真正属于自己。</p>
            </div>
            <div class="detail-tags"><span>#${escapeHtml(note.subject)}</span><span>#${escapeHtml(note.tag)}</span><span>#今日复盘</span></div>
          </article>
          <section class="recommend-section">
            <div class="list-heading"><div><span class="section-kicker">CONTINUE</span><h2>接着看</h2></div></div>
            ${DATA.recommendations
              .map(
                (item) => `<button type="button" class="recommend-card tone-${item.tone}" data-action="recommend"><span>${escapeHtml(item.meta)}</span><strong>${escapeHtml(item.title)}</strong>${icon("arrow", 17)}</button>`
              )
              .join("")}
          </section>
        </div>
      </div>`;
  }

  function settingRow(title, value, detail, key) {
    const switchValue = typeof value === "boolean";
    return `
      <button type="button" class="setting-row" data-action="setting" data-key="${key}">
        <span>${title}</span>
        <span class="setting-detail">
          ${detail ? `<small>${detail}</small>` : ""}
          ${
            switchValue
              ? `<i class="mini-switch ${value ? "is-on" : ""}"><b></b></i>`
              : `<em>${escapeHtml(value)}</em>`
          }
        </span>
      </button>`;
  }

  function mineScreen() {
    const themeNames = ["纸页", "海盐", "深夜"];
    return `
      <div class="mine-screen" data-screen-label="03 我的">
        <header class="mine-hero">
          <div class="avatar-mark">A</div>
          <h1>${escapeHtml(DATA.user.name)}</h1>
          <p>${escapeHtml(DATA.user.subtitle)}</p>
        </header>
        <div class="mine-scroll">
          <section class="settings-group">
            ${settingRow("切换主题", themeNames[state.settings.themeIndex], "", "cycle-theme")}
            ${settingRow("语言切换", "简体中文", "", "language")}
            ${settingRow("震动反馈", state.settings.vibration, "", "vibration")}
            ${settingRow("强制全屏详情", state.settings.fullscreen, "大屏下关闭双栏", "fullscreen")}
            ${settingRow("灰度模式", state.settings.grey, "", "grey")}
          </section>
          <section class="settings-group">
            ${settingRow("检测更新", "1.7.0", "", "update")}
            ${settingRow("关于", "进步笔记", "", "about")}
          </section>
          <button type="button" class="logout-button" data-action="open-logout">退出登录</button>
        </div>
        ${bottomNav()}
      </div>`;
  }

  function uploadSheet() {
    const draft = state.upload;
    return `
      <div class="sheet-backdrop" data-action="close-upload">
        <section class="upload-sheet" data-stop="true" data-screen-label="04 上传笔记">
          <div class="sheet-handle"></div>
          <div class="sheet-title">
            <div><span class="section-kicker">NEW NOTE</span><h2>记录今天的进步</h2></div>
            <button type="button" class="icon-button" data-action="close-upload">${icon("close", 20)}</button>
          </div>
          <label class="field-label" for="upload-title">标题</label>
          <input id="upload-title" class="text-field" value="${escapeHtml(draft.title)}" placeholder="例如：削弱题的三个判断入口">
          <label class="field-label">科目</label>
          <div class="subject-switch">
            <button type="button" data-action="upload-subject" data-value="行测" class="${draft.subject === "行测" ? "is-active" : ""}">行测</button>
            <button type="button" data-action="upload-subject" data-value="申论" class="${draft.subject === "申论" ? "is-active" : ""}">申论</button>
          </div>
          <label class="field-label" for="upload-content">正文</label>
          <textarea id="upload-content" class="text-area" placeholder="写下判断过程、错因或下一步行动">${escapeHtml(draft.content)}</textarea>
          <div class="media-actions">
            <button type="button" data-action="add-media" data-media="image">${icon("image", 18)}选择图片</button>
            <button type="button" data-action="add-media" data-media="video">${icon("video", 18)}选择视频</button>
          </div>
          ${draft.media
            .map(
              (item, index) => `<div class="media-row"><span>${icon(item.type === "video" ? "video" : "image", 17)}${escapeHtml(item.name)}</span><button type="button" data-action="remove-media" data-index="${index}" aria-label="移除媒体">${icon("trash", 17)}</button></div>`
            )
            .join("")}
          ${draft.error ? `<p class="form-error">${escapeHtml(draft.error)}</p>` : ""}
          <div class="sheet-actions">
            <button type="button" class="secondary-action" data-action="save-note" data-status="草稿">保存草稿</button>
            <button type="button" class="primary-action" data-action="save-note" data-status="已发布">发布笔记</button>
          </div>
        </section>
      </div>`;
  }

  function logoutConfirm() {
    return `
      <div class="sheet-backdrop" data-action="close-logout">
        <div class="confirm-card" data-stop="true" data-screen-label="05 退出确认">
          <span class="section-kicker">SIGN OUT</span>
          <h2>确认退出登录？</h2>
          <p>这是交互原型，不会影响真实账号。</p>
          <div class="sheet-actions">
            <button type="button" class="secondary-action" data-action="close-logout">取消</button>
            <button type="button" class="primary-action danger-action" data-action="confirm-logout">确认退出</button>
          </div>
        </div>
      </div>`;
  }

  function render() {
    applyTheme();
    const content =
      state.view === "detail"
        ? detailScreen()
        : state.tab === "mine"
        ? mineScreen()
        : notesScreen();
    root.innerHTML = `
      ${content}
      ${state.uploadOpen ? uploadSheet() : ""}
      ${state.logoutOpen ? logoutConfirm() : ""}
      ${state.toast ? `<div class="toast">${escapeHtml(state.toast)}</div>` : ""}
    `;
    syncStylePanel();
    const search = document.getElementById("search-input");
    if (search && state.searchOpen) {
      search.focus();
      search.setSelectionRange(search.value.length, search.value.length);
    }
  }

  function addNote(status) {
    const title = state.upload.title.trim();
    if (!title) {
      state.upload.error = "先写下这次想记住的标题";
      render();
      return;
    }
    state.notes.unshift({
      id: `N-${String(Date.now()).slice(-6)}`,
      title,
      subject: state.upload.subject,
      status,
      summary: state.upload.content.trim() || "这次的记录还没有正文，先把标题留下，稍后继续补充。",
      date: "刚刚",
      mediaCount: state.upload.media.length,
      mediaType: state.upload.media.some((item) => item.type === "video") ? "视频" : "图文",
      duration: "1 分钟",
      tone: "sage",
      tag: state.upload.subject === "申论" ? "申论表达" : "今日练习",
    });
    state.upload = { title: "", content: "", subject: "行测", media: [], error: "" };
    state.uploadOpen = false;
    state.tab = "notes";
    state.view = "list";
    state.subject = "全部科目";
    state.status = "全部状态";
    saveState();
    showToast(status === "草稿" ? "草稿已保存" : "笔记已发布");
  }

  root.addEventListener("click", (event) => {
    const button = event.target.closest("[data-action]");
    if (!button) {
      return;
    }
    const stopZone = event.target.closest("[data-stop]");
    if (stopZone && !stopZone.contains(button)) return;
    const action = button.dataset.action;
    if (action === "toggle-search") {
      state.searchOpen = !state.searchOpen;
      if (!state.searchOpen) state.query = "";
      render();
    } else if (action === "filter-menu") {
      state.filterOpen = state.filterOpen === button.dataset.filter ? "" : button.dataset.filter;
      render();
    } else if (action === "pick-filter") {
      if (button.dataset.filter === "subject") state.subject = button.dataset.value;
      if (button.dataset.filter === "status") state.status = button.dataset.value;
      state.filterOpen = "";
      render();
    } else if (action === "open-note") {
      state.detailId = button.dataset.noteId;
      state.view = "detail";
      state.slide = 0;
      render();
    } else if (action === "back-to-list") {
      state.view = "list";
      state.detailId = null;
      render();
    } else if (action === "slide") {
      state.slide = Number(button.dataset.index);
      render();
    } else if (action === "play-video") {
      showToast("视频播放为原型模拟");
    } else if (action === "bookmark") {
      showToast("已收藏到原型书架");
    } else if (action === "recommend") {
      showToast("推荐内容将在正式版本中打开");
    } else if (action === "tab") {
      state.tab = button.dataset.tab;
      state.view = "list";
      state.searchOpen = false;
      state.filterOpen = "";
      render();
    } else if (action === "open-upload") {
      state.uploadOpen = true;
      render();
    } else if (action === "close-upload") {
      state.uploadOpen = false;
      state.upload.error = "";
      render();
    } else if (action === "upload-subject") {
      state.upload.subject = button.dataset.value;
      render();
    } else if (action === "add-media") {
      const count = state.upload.media.length + 1;
      state.upload.media.push({
        type: button.dataset.media,
        name: button.dataset.media === "video" ? `复盘片段 ${count}.mp4` : `学习截图 ${count}.png`,
      });
      render();
    } else if (action === "remove-media") {
      state.upload.media.splice(Number(button.dataset.index), 1);
      render();
    } else if (action === "save-note") {
      addNote(button.dataset.status);
    } else if (action === "setting") {
      const key = button.dataset.key;
      if (key === "cycle-theme") {
        state.settings.themeIndex = (state.settings.themeIndex + 1) % 3;
        state.style.theme = ["paper", "tide", "night"][state.settings.themeIndex];
        saveState();
        render();
      } else if (key === "vibration" || key === "fullscreen" || key === "grey") {
        state.settings[key] = !state.settings[key];
        saveState();
        render();
      } else if (key === "language") {
        showToast("语言切换为原型演示");
      } else if (key === "update") {
        showToast("已经是当前最新版本");
      } else if (key === "about") {
        showToast("进步笔记 · 移动端交互原型");
      }
    } else if (action === "open-logout") {
      state.logoutOpen = true;
      render();
    } else if (action === "close-logout") {
      state.logoutOpen = false;
      render();
    } else if (action === "confirm-logout") {
      state.logoutOpen = false;
      showToast("已退出登录（原型模拟）");
    }
  });

  root.addEventListener("input", (event) => {
    if (event.target.id === "search-input") {
      state.query = event.target.value;
      render();
    } else if (event.target.id === "upload-title") {
      state.upload.title = event.target.value;
      state.upload.error = "";
    } else if (event.target.id === "upload-content") {
      state.upload.content = event.target.value;
    }
  });

  function syncStylePanel() {
    document.querySelectorAll('.style-segment[data-setting="theme"] button').forEach((button) => {
      button.classList.toggle("is-active", button.dataset.value === state.style.theme);
    });
    document.querySelectorAll('.style-segment[data-setting="density"] button').forEach((button) => {
      button.classList.toggle("is-active", button.dataset.value === state.style.density);
    });
    radiusControl.value = state.style.radius;
    radiusValue.textContent = `${state.style.radius}px`;
    mediaSetting.classList.toggle("is-on", state.style.showMedia);
    mediaSetting.setAttribute("aria-checked", String(state.style.showMedia));
  }

  document.getElementById("style-launch").addEventListener("click", () => {
    stylePanel.hidden = !stylePanel.hidden;
  });
  document.getElementById("style-close").addEventListener("click", () => {
    stylePanel.hidden = true;
  });
  stylePanel.addEventListener("click", (event) => {
    const button = event.target.closest("button[data-value]");
    if (!button) return;
    const setting = button.parentElement.dataset.setting;
    state.style[setting] = button.dataset.value;
    if (setting === "theme") {
      state.settings.themeIndex = ["paper", "tide", "night"].indexOf(button.dataset.value);
    }
    saveState();
    render();
  });
  radiusControl.addEventListener("input", () => {
    state.style.radius = Number(radiusControl.value);
    saveState();
    render();
  });
  mediaSetting.addEventListener("click", () => {
    state.style.showMedia = !state.style.showMedia;
    saveState();
    render();
  });

  render();
})();
