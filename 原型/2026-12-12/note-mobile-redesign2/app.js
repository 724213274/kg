/*
 * Design redline process adapted from unslop by Damir Sokolovsky,
 * licensed CC BY 4.0.
 */
(function () {
  "use strict";

  const DATA = window.NOTE_MOCK_2;
  const root = document.getElementById("app-root");
  const displayPanel = document.getElementById("display-panel");
  const STORAGE_KEY = "note-mobile-redesign2";

  const ICONS = {
    search: '<circle cx="11" cy="11" r="6.5"></circle><path d="M16 16l4 4"></path>',
    display: '<path d="M4 7h16M4 17h16"></path><circle cx="9" cy="7" r="2"></circle><circle cx="15" cy="17" r="2"></circle>',
    plus: '<path d="M12 5v14M5 12h14"></path>',
    back: '<path d="M15 5l-7 7 7 7"></path>',
    bookmark: '<path d="M7 4h10v16l-5-3-5 3z"></path>',
    more: '<circle cx="5" cy="12" r="1"></circle><circle cx="12" cy="12" r="1"></circle><circle cx="19" cy="12" r="1"></circle>',
    clock: '<circle cx="12" cy="12" r="8"></circle><path d="M12 7.5V12l3 2"></path>',
    image: '<rect x="4" y="5" width="16" height="14" rx="2"></rect><circle cx="9" cy="10" r="1.5"></circle><path d="M5 17l4.2-4.2 3.3 3.3 2.3-2.3L19 18"></path>',
    video: '<rect x="4" y="5" width="16" height="14" rx="2"></rect><path d="M10 9l5 3-5 3z"></path>',
    note: '<path d="M6 4h12v16H6z"></path><path d="M9 8h6M9 12h6M9 16h4"></path>',
    user: '<circle cx="12" cy="8" r="3.5"></circle><path d="M5.5 20c.6-4 3-6 6.5-6s5.9 2 6.5 6"></path>',
    close: '<path d="M6 6l12 12M18 6L6 18"></path>',
    trash: '<path d="M6 7h12M9 7V5h6v2M8 7l.7 13h6.6L16 7"></path>',
    arrow: '<path d="M5 12h14M14 7l5 5-5 5"></path>',
  };

  function icon(name, size = 20, strokeWidth = 1.5) {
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

  function loadSaved() {
    try {
      return JSON.parse(localStorage.getItem(STORAGE_KEY) || "null") || {};
    } catch (_) {
      return {};
    }
  }

  const saved = loadSaved();
  const state = {
    tab: "notes",
    view: "list",
    detailId: null,
    slide: 0,
    query: "",
    searchOpen: false,
    subject: "全部科目",
    status: "全部状态",
    filterOpen: "",
    uploadOpen: false,
    logoutOpen: false,
    toast: "",
    bookmark: false,
    notes: Array.isArray(saved.notes) && saved.notes.length ? saved.notes : DATA.notes.slice(),
    display: Object.assign(
      { textSize: "standard", density: "comfortable", showMedia: true },
      saved.display || {}
    ),
    settings: Object.assign(
      { vibration: true, fullscreen: false, grey: false, language: 0 },
      saved.settings || {}
    ),
    upload: {
      title: "",
      subject: "行测",
      content: "",
      files: [],
      error: "",
    },
  };

  function save() {
    try {
      localStorage.setItem(
        STORAGE_KEY,
        JSON.stringify({
          notes: state.notes,
          display: state.display,
          settings: state.settings,
        })
      );
    } catch (_) {
      // The prototype remains usable when local file storage is unavailable.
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

  function subjectClass(subject) {
    if (subject === "申论") return "olive";
    if (subject === "复盘") return "gold";
    return "";
  }

  function statusClass(status) {
    return status === "草稿" ? "draft" : "published";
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

  function weekSection() {
    const total = DATA.week.reduce((sum, day) => sum + day.count, 0);
    return `
      <section class="week-section" data-screen-label="本周记录">
        <div class="week-heading">
          <div>
            <h1>笔记</h1>
            <p>把今天弄懂的事，留给下一次卡住的自己</p>
          </div>
          <span class="week-total">本周 ${total} 篇</span>
        </div>
        <div class="week-ticks" aria-label="本周每日记录数">
          ${DATA.week
            .map(
              (day) => `
                <span class="day-tick ${day.count > 0 ? "has-activity" : "no-activity"} ${day.current ? "is-current" : ""}">
                  <span class="tick-bars" aria-label="${day.label} ${day.count} 篇">
                    ${day.count > 0 ? Array.from({ length: Math.min(day.count, 3) }).map((_, index) => `<i style="opacity:${1 - index * 0.22}"></i>`).join("") : ""}
                  </span>
                  <span>${day.label}</span>
                </span>`
            )
            .join("")}
        </div>
      </section>`;
  }

  function filterMenu() {
    const open = state.filterOpen;
    const options = open === "subject" ? ["全部科目", "行测", "申论"] : ["全部状态", "已发布", "草稿"];
    const current = open === "subject" ? state.subject : state.status;
    return `
      <div class="filter-bar-wrap">
        <div class="filter-bar">
          <button type="button" data-action="filter-menu" data-filter="subject" class="${open === "subject" ? "is-open" : ""}">
            <span>${escapeHtml(state.subject)}</span>
            <span class="filter-caret ${open === "subject" ? "up" : ""}">⌄</span>
          </button>
          <span class="filter-divider"></span>
          <button type="button" data-action="filter-menu" data-filter="status" class="${open === "status" ? "is-open" : ""}">
            <span>${escapeHtml(state.status)}</span>
            <span class="filter-caret ${open === "status" ? "up" : ""}">⌄</span>
          </button>
        </div>
        ${
          open
            ? `<div class="filter-popover">${options
                .map(
                  (option) => `
                    <button type="button" data-action="select-filter" data-filter="${open}" data-value="${option}" class="${option === current ? "is-selected" : ""}">
                      <span>${option}</span>
                      ${option === current ? "已选" : ""}
                    </button>`
                )
                .join("")}</div>`
            : ""
        }
      </div>`;
  }

  function filteredNotes() {
    const query = state.query.trim().toLowerCase();
    return state.notes.filter((note) => {
      const subjectMatch = state.subject === "全部科目" || note.subject === state.subject;
      const statusMatch = state.status === "全部状态" || note.status === state.status;
      const text = `${note.title} ${note.summary} ${note.tag}`.toLowerCase();
      return subjectMatch && statusMatch && text.includes(query);
    });
  }

  function featurePreview() {
    return `
      <div class="feature-preview" aria-label="学习笔记预览">
        <span class="preview-page-tab">判断推理</span>
        <span class="preview-lines"><i></i><i></i><i></i><i></i></span>
        <span class="annotation-box"></span>
      </div>`;
  }

  function compactThumb(note) {
    return `<span class="compact-thumb ${note.mediaType === "视频" ? "video" : ""}" aria-label="${escapeHtml(note.mediaType)}">${
      note.mediaType === "视频" ? "" : icon("image", 22)
    }</span>`;
  }

  function noteEntry(note, featured = false) {
    const hasThumb = state.display.showMedia && note.mediaCount > 0 && !featured;
    return `
      <button type="button" class="note-entry ${featured ? "is-featured" : ""}" data-action="open-note" data-note-id="${note.id}">
        <div class="entry-meta">
          <span class="subject-text ${subjectClass(note.subject)}">${escapeHtml(note.subject)}</span>
          <span class="status-text ${statusClass(note.status)}">${escapeHtml(note.status)}</span>
          <time>${escapeHtml(note.date)}</time>
        </div>
        ${hasThumb ? compactThumb(note) : ""}
        <strong class="note-title">${escapeHtml(note.title)}</strong>
        <span class="note-summary">${escapeHtml(note.summary)}</span>
        ${featured && state.display.showMedia ? featurePreview() : ""}
        <div class="entry-footer">
          <span>${escapeHtml(note.tag)}</span>
          <span>${icon("clock", 13)}${escapeHtml(note.readTime)}</span>
          ${
            state.display.showMedia
              ? `<span>${icon(note.mediaType === "视频" ? "video" : "image", 13)}${note.mediaCount || "无"}${note.mediaCount ? " 个媒体" : "媒体"}</span>`
              : ""
          }
        </div>
      </button>`;
  }

  function groupNotes(notes) {
    if (!notes.length) {
      return `
        <div class="empty-state">
          ${icon("search", 28)}
          <strong>没有符合条件的笔记</strong>
          <p>换一个科目、状态或关键词</p>
        </div>`;
    }
    const groups = [];
    notes.forEach((note) => {
      const label = note.date.startsWith("今天") ? "今天" : note.date.startsWith("昨天") ? "昨天" : "更早";
      let group = groups.find((item) => item.label === label);
      if (!group) {
        group = { label, notes: [] };
        groups.push(group);
      }
      group.notes.push(note);
    });
    return groups
      .map(
        (group, groupIndex) => `
          <section class="note-group" data-screen-label="${group.label}">
            <div class="group-heading">
              <h2>${group.label}</h2>
              <span>${group.notes.length} 篇</span>
            </div>
            <div class="note-list">
              ${group.notes
                .map((note, noteIndex) => noteEntry(note, groupIndex === 0 && noteIndex === 0 && note.featured))
                .join("")}
            </div>
          </section>`
      )
      .join("");
  }

  function notesScreen() {
    return `
      <div class="notes-screen" data-screen-label="笔记列表">
        <header class="app-header">
          <div class="brand-block">
            <span class="brand-mark">进</span>
            <div class="brand-copy">
              <strong>进步笔记</strong>
              <span>12 月 12 日，周六</span>
            </div>
          </div>
          <div class="header-actions">
            <button type="button" class="icon-button" data-action="toggle-search" aria-label="搜索">${icon("search", 21)}</button>
            <button type="button" class="icon-button" data-action="open-display" aria-label="显示设置">${icon("display", 21)}</button>
          </div>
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
            ${weekSection()}
            ${filterMenu()}
            ${groupNotes(filteredNotes())}
          </div>
        </div>
        <button type="button" class="write-note-button" data-action="open-upload">
          ${icon("plus", 20, 1.8)}
          写笔记
        </button>
        ${bottomNav()}
      </div>`;
  }

  function articleMedia(note, slide) {
    if (slide === 1) {
      return `
        <div class="article-media is-quote" data-screen-label="笔记媒体摘录">
          <div class="article-page">
            <span class="article-page-tab">摘录</span>
            <div class="article-page-copy">
              <strong>先找结论，再找论据到结论之间缺了什么。</strong>
              <span>来自这次重做时留下的判断顺序</span>
            </div>
          </div>
        </div>`;
    }
    if (slide === 2) {
      return `
        <div class="article-media is-video" data-screen-label="笔记媒体视频">
          <div class="article-page">
            <span class="article-page-tab">视频</span>
            <div class="article-page-copy">
              <button type="button" class="video-play-large" data-action="play-video" aria-label="播放视频"><span></span></button>
              <strong>重做削弱题的两步</strong>
              <span>00:42</span>
            </div>
          </div>
        </div>`;
    }
    return `
      <div class="article-media" data-screen-label="笔记媒体页面">
        <div class="article-page">
          <span class="article-page-tab">${escapeHtml(note.tag)}</span>
          <div class="article-page-copy">
            <strong>${escapeHtml(note.title)}</strong>
            <span>${escapeHtml(note.summary)}</span>
          </div>
          <span class="article-mark"></span>
        </div>
      </div>`;
  }

  function detailScreen() {
    const note = selectedNote();
    const slides = Math.min(3, Math.max(1, note.mediaCount || 1));
    const slide = Math.min(state.slide, slides - 1);
    const related = state.notes.filter((item) => item.id !== note.id).slice(0, 2);
    return `
      <div class="detail-screen" data-screen-label="笔记详情">
        <header class="detail-header">
          <button type="button" class="icon-button" data-action="back" aria-label="返回">${icon("back", 23)}</button>
          <span>${escapeHtml(note.subject)}笔记</span>
          <button type="button" class="icon-button ${state.bookmark ? "is-bookmarked" : ""}" data-action="bookmark" aria-label="收藏" aria-pressed="${state.bookmark}">
            ${icon("bookmark", 21)}
          </button>
        </header>
        <div class="detail-scroll">
          <div style="position:relative">
            ${articleMedia(note, slide)}
            ${
              slides > 1
                ? `<div class="media-pager">${Array.from({ length: slides })
                    .map((_, index) => `<button type="button" data-action="slide" data-index="${index}" class="${slide === index ? "is-active" : ""}" aria-label="第 ${index + 1} 页"></button>`)
                    .join("")}</div>`
                : ""
            }
          </div>
          <article class="article-copy">
            <div class="article-kicker">
              <span>${escapeHtml(note.subject)}</span>
              <span>${escapeHtml(note.date)}</span>
              <span>${escapeHtml(note.readTime)}</span>
            </div>
            <h1>${escapeHtml(note.title)}</h1>
            <p class="article-lead">${escapeHtml(note.summary)}</p>
            <div class="article-rule"></div>
            <div class="article-body">
              ${DATA.detail.paragraphs.map((paragraph) => `<p>${escapeHtml(paragraph)}</p>`).join("")}
            </div>
            <div class="article-endmark">${escapeHtml(note.tag)} · 今日复盘</div>
          </article>
          <section class="related-section">
            <h2>接着看</h2>
            ${related
              .map(
                (item) => `
                  <button type="button" class="related-item" data-action="open-related" data-note-id="${item.id}">
                    <span>${escapeHtml(item.title)}<small>${escapeHtml(item.subject)} · ${escapeHtml(item.readTime)}</small></span>
                    ${icon("arrow", 16)}
                  </button>`
              )
              .join("")}
          </section>
        </div>
      </div>`;
  }

  function editorSheet() {
    return `
      <div class="sheet-layer" data-action="close-upload">
        <section class="editor-sheet" data-stop="true" data-screen-label="写笔记">
          <div class="sheet-grabber"></div>
          <div class="editor-heading">
            <h2>写笔记</h2>
            <button type="button" class="icon-button" data-action="close-upload" aria-label="关闭">${icon("close", 20)}</button>
          </div>
          <label class="field-label" for="upload-title">标题</label>
          <input id="upload-title" class="line-input" value="${escapeHtml(state.upload.title)}" placeholder="这次最想记住什么">
          <label class="field-label">科目</label>
          <div class="subject-select">
            <button type="button" data-action="upload-subject" data-value="行测" class="${state.upload.subject === "行测" ? "is-active" : ""}">行测</button>
            <button type="button" data-action="upload-subject" data-value="申论" class="${state.upload.subject === "申论" ? "is-active" : ""}">申论</button>
          </div>
          <label class="field-label" for="upload-content">正文</label>
          <textarea id="upload-content" class="line-textarea" placeholder="写下判断过程、错因或下一步">${escapeHtml(state.upload.content)}</textarea>
          <div class="attach-row">
            <button type="button" data-action="attach" data-file-type="image">${icon("image", 17)}图片</button>
            <button type="button" data-action="attach" data-file-type="video">${icon("video", 17)}视频</button>
          </div>
          ${state.upload.files
            .map(
              (file, index) => `
                <div class="attached-file">
                  <span>${icon(file.type === "video" ? "video" : "image", 15)}${escapeHtml(file.name)}</span>
                  <button type="button" data-action="remove-file" data-index="${index}" aria-label="移除">${icon("trash", 15)}</button>
                </div>`
            )
            .join("")}
          ${state.upload.error ? `<p class="form-error">${escapeHtml(state.upload.error)}</p>` : ""}
          <div class="editor-actions">
            <button type="button" class="secondary-button" data-action="save-note" data-status="草稿">保存草稿</button>
            <button type="button" class="primary-button" data-action="save-note" data-status="已发布">发布</button>
          </div>
        </section>
      </div>`;
  }

  function logoutConfirm() {
    return `
      <div class="confirm-layer" data-action="close-logout">
        <div class="confirm-dialog" data-stop="true" data-screen-label="退出确认">
          <h2>确认退出登录</h2>
          <p>这是交互原型，不会退出你的真实账号。</p>
          <div class="editor-actions">
            <button type="button" class="secondary-button" data-action="close-logout">取消</button>
            <button type="button" class="primary-button" data-action="confirm-logout">确认退出</button>
          </div>
        </div>
      </div>`;
  }

  function settingRow(title, value, key, asSwitch = false) {
    return `
      <button type="button" class="setting-row" data-action="setting" data-key="${key}">
        <span>${title}</span>
        <span class="setting-value">
          ${asSwitch ? `<i class="switch-control-small ${value ? "is-on" : ""}"></i>` : escapeHtml(value)}
        </span>
      </button>`;
  }

  function mineScreen() {
    const languages = ["跟随系统", "简体中文", "English"];
    return `
      <div class="mine-screen" data-screen-label="我的">
        <header class="mine-header">
          <div class="mine-profile">
            <span class="avatar-initial">A</span>
            <div>
              <h1>${escapeHtml(DATA.user.name)}</h1>
              <p>${escapeHtml(DATA.user.joined)}</p>
            </div>
          </div>
        </header>
        <div class="mine-scroll">
          <section class="settings-section">
            <span class="settings-section-title">阅读</span>
            ${settingRow("正文大小", state.display.textSize === "large" ? "较大" : "标准", "open-display")}
            ${settingRow("列表密度", state.display.density === "compact" ? "紧凑" : "舒展", "density")}
            ${settingRow("显示媒体摘要", state.display.showMedia, "media", true)}
          </section>
          <section class="settings-section">
            <span class="settings-section-title">偏好</span>
            ${settingRow("语言", languages[state.settings.language], "language")}
            ${settingRow("震动反馈", state.settings.vibration, "vibration", true)}
            ${settingRow("强制全屏详情", state.settings.fullscreen, "fullscreen", true)}
            ${settingRow("灰度模式", state.settings.grey, "grey", true)}
          </section>
          <section class="settings-section">
            <span class="settings-section-title">应用</span>
            ${settingRow("检测更新", "1.7.0", "update")}
            ${settingRow("关于进步笔记", "查看", "about")}
          </section>
          <button type="button" class="logout-row" data-action="open-logout">退出登录</button>
        </div>
        ${bottomNav()}
      </div>`;
  }

  function render() {
    root.className = `app-shell ${state.display.textSize === "large" ? "text-large" : ""} ${
      state.display.density === "compact" ? "density-compact" : ""
    }`;
    const content =
      state.view === "detail" ? detailScreen() : state.tab === "mine" ? mineScreen() : notesScreen();
    root.innerHTML = `
      ${content}
      ${state.uploadOpen ? editorSheet() : ""}
      ${state.logoutOpen ? logoutConfirm() : ""}
      ${state.toast ? `<div class="toast">${escapeHtml(state.toast)}</div>` : ""}
    `;
    syncDisplayPanel();
    const input = document.getElementById("search-input");
    if (input && state.searchOpen) {
      input.focus();
      input.setSelectionRange(input.value.length, input.value.length);
    }
  }

  function addNote(status) {
    if (!state.upload.title.trim()) {
      state.upload.error = "先写一个标题";
      render();
      return;
    }
    const subject = state.upload.subject;
    state.notes.unshift({
      id: `note-${Date.now()}`,
      title: state.upload.title.trim(),
      subject,
      status,
      summary: state.upload.content.trim() || "这次只留下了标题，正文还可以继续补充。",
      date: "刚刚",
      tag: subject === "申论" ? "申论表达" : "今日练习",
      readTime: "1 分钟",
      mediaCount: state.upload.files.length,
      mediaType: state.upload.files.some((file) => file.type === "video") ? "视频" : "图文",
      tone: subject === "申论" ? "olive" : "vermilion",
      featured: false,
    });
    state.upload = { title: "", subject: "行测", content: "", files: [], error: "" };
    state.uploadOpen = false;
    state.tab = "notes";
    state.view = "list";
    state.subject = "全部科目";
    state.status = "全部状态";
    save();
    showToast(status === "草稿" ? "草稿已保存" : "笔记已发布");
  }

  root.addEventListener("click", (event) => {
    const actionEl = event.target.closest("[data-action]");
    if (!actionEl) return;
    const stopZone = event.target.closest("[data-stop]");
    if (stopZone && !stopZone.contains(actionEl)) return;
    const action = actionEl.dataset.action;

    if (action === "toggle-search") {
      state.searchOpen = !state.searchOpen;
      if (!state.searchOpen) state.query = "";
      render();
    } else if (action === "filter-menu") {
      state.filterOpen = state.filterOpen === actionEl.dataset.filter ? "" : actionEl.dataset.filter;
      render();
    } else if (action === "select-filter") {
      if (actionEl.dataset.filter === "subject") state.subject = actionEl.dataset.value;
      if (actionEl.dataset.filter === "status") state.status = actionEl.dataset.value;
      state.filterOpen = "";
      render();
    } else if (action === "open-note") {
      state.detailId = actionEl.dataset.noteId;
      state.view = "detail";
      state.slide = 0;
      state.bookmark = false;
      render();
    } else if (action === "back") {
      state.view = "list";
      state.detailId = null;
      render();
    } else if (action === "slide") {
      state.slide = Number(actionEl.dataset.index);
      render();
    } else if (action === "play-video") {
      showToast("视频播放为原型演示");
    } else if (action === "bookmark") {
      state.bookmark = !state.bookmark;
      showToast(state.bookmark ? "已收藏" : "已取消收藏");
    } else if (action === "open-related") {
      state.detailId = actionEl.dataset.noteId;
      state.slide = 0;
      state.bookmark = false;
      render();
    } else if (action === "open-display") {
      displayPanel.hidden = false;
    } else if (action === "tab") {
      state.tab = actionEl.dataset.tab;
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
      state.upload.subject = actionEl.dataset.value;
      render();
    } else if (action === "attach") {
      const number = state.upload.files.length + 1;
      state.upload.files.push({
        type: actionEl.dataset.fileType,
        name: actionEl.dataset.fileType === "video" ? `复盘片段${number}.mp4` : `题目截图${number}.png`,
      });
      render();
    } else if (action === "remove-file") {
      state.upload.files.splice(Number(actionEl.dataset.index), 1);
      render();
    } else if (action === "save-note") {
      addNote(actionEl.dataset.status);
    } else if (action === "setting") {
      const key = actionEl.dataset.key;
      if (key === "open-display") {
        displayPanel.hidden = false;
      } else if (key === "density") {
        state.display.density = state.display.density === "compact" ? "comfortable" : "compact";
        save();
        render();
      } else if (key === "media") {
        state.display.showMedia = !state.display.showMedia;
        save();
        render();
      } else if (key === "language") {
        state.settings.language = (state.settings.language + 1) % 3;
        save();
        render();
      } else if (key === "vibration" || key === "fullscreen" || key === "grey") {
        state.settings[key] = !state.settings[key];
        save();
        render();
      } else if (key === "update") {
        showToast("已经是当前版本");
      } else if (key === "about") {
        showToast("进步笔记 1.7.0");
      }
    } else if (action === "open-logout") {
      state.logoutOpen = true;
      render();
    } else if (action === "close-logout") {
      state.logoutOpen = false;
      render();
    } else if (action === "confirm-logout") {
      state.logoutOpen = false;
      showToast("已退出登录");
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

  function syncDisplayPanel() {
    document.querySelectorAll(".segment-control").forEach((control) => {
      const setting = control.dataset.setting;
      control.querySelectorAll("button").forEach((button) => {
        button.classList.toggle("is-active", state.display[setting] === button.dataset.value);
      });
    });
    const mediaToggle = document.getElementById("media-toggle");
    mediaToggle.classList.toggle("is-on", state.display.showMedia);
    mediaToggle.setAttribute("aria-checked", String(state.display.showMedia));
  }

  displayPanel.addEventListener("click", (event) => {
    if (event.target.id === "display-close") {
      displayPanel.hidden = true;
      return;
    }
    if (event.target.id === "media-toggle") {
      state.display.showMedia = !state.display.showMedia;
      save();
      render();
      return;
    }
    const button = event.target.closest(".segment-control button");
    if (!button) return;
    const setting = button.parentElement.dataset.setting;
    state.display[setting] = button.dataset.value;
    save();
    render();
  });

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") {
      displayPanel.hidden = true;
      state.filterOpen = "";
      state.searchOpen = false;
      state.uploadOpen = false;
      state.logoutOpen = false;
      render();
    }
  });

  render();
})();
