/*
 * Redesign informed by unslop by Damir Sokolovsky, licensed CC BY 4.0.
 */
(function () {
  "use strict";

  const DATA = window.NOTE_MOCK_3;
  const root = document.getElementById("app-root");
  const STORAGE_KEY = "note-mobile-redesign3";

  const ICONS = {
    search: '<circle cx="11" cy="11" r="6.5"></circle><path d="M16 16l4 4"></path>',
    plus: '<path d="M12 5v14M5 12h14"></path>',
    back: '<path d="M15 5l-7 7 7 7"></path>',
    chevron: '<path d="M9 5l7 7-7 7"></path>',
    clock: '<circle cx="12" cy="12" r="8"></circle><path d="M12 7.5V12l3 2"></path>',
    image: '<rect x="4" y="5" width="16" height="14" rx="2"></rect><circle cx="9" cy="10" r="1.5"></circle><path d="M5 17l4.2-4.2 3.3 3.3 2.3-2.3L19 18"></path>',
    video: '<rect x="4" y="5" width="16" height="14" rx="2"></rect><path d="M10 9l5 3-5 3z"></path>',
    note: '<path d="M6 4h12v16H6z"></path><path d="M9 8h6M9 12h6M9 16h4"></path>',
    user: '<circle cx="12" cy="8" r="3.5"></circle><path d="M5.5 20c.6-4 3-6 6.5-6s5.9 2 6.5 6"></path>',
    close: '<path d="M6 6l12 12M18 6L6 18"></path>',
    trash: '<path d="M6 7h12M9 7V5h6v2M8 7l.7 13h6.6L16 7"></path>',
    play: '<path d="M9 6l9 6-9 6z"></path>',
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
    fullMedia: false,
    searchOpen: false,
    query: "",
    subject: "全部科目",
    status: "全部状态",
    filterOpen: "",
    uploadOpen: false,
    logoutOpen: false,
    toast: "",
    notes: Array.isArray(saved.notes) && saved.notes.length ? saved.notes : DATA.notes.slice(),
    settings: Object.assign(
      { theme: 0, language: 0, vibration: true, fullscreen: false, grey: false },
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
        JSON.stringify({ notes: state.notes, settings: state.settings })
      );
    } catch (_) {
      // Direct file mode still works if local storage is unavailable.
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

  function subjectTone(subject) {
    return subject === "申论" ? "green" : "";
  }

  function publishClass(status) {
    return status === "草稿" ? "draft" : "";
  }

  function bottomNav() {
    return `
      <nav class="bottom-navigation" aria-label="主导航">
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

  function weekOverview() {
    const total = DATA.week.reduce((sum, day) => sum + day.count, 0);
    return `
      <section class="week-panel" data-screen-label="本周记录">
        <div class="week-summary">
          <div>
            <h2>本周记录</h2>
            <p>每天留下的判断，会变成下次答题的捷径</p>
          </div>
          <span class="week-total"><strong>${total}</strong>篇</span>
        </div>
        <div class="study-week" aria-label="本周学习记录">
          ${DATA.week
            .map(
              (day) => `
                <span class="study-day ${day.count ? "has-note" : "is-empty"} ${day.active ? "is-today" : ""}">
                  <span class="study-marks" aria-label="${day.count} 篇">
                    ${
                      day.count
                        ? Array.from({ length: Math.min(3, day.count) })
                            .map((_, index) => `<i style="opacity:${1 - index * 0.22}"></i>`)
                            .join("")
                        : ""
                    }
                  </span>
                  <span>${day.label}</span>
                </span>`
            )
            .join("")}
        </div>
      </section>`;
  }

  function filterBar() {
    const open = state.filterOpen;
    const options = open === "subject" ? ["全部科目", "行测", "申论"] : ["全部状态", "已发布", "草稿"];
    const current = open === "subject" ? state.subject : state.status;
    return `
      <div class="filter-shell">
        <div class="filter-bar">
          <button type="button" data-action="filter-open" data-filter="subject">
            <span>${escapeHtml(state.subject)}</span>
            <span class="filter-arrow ${open === "subject" ? "up" : ""}">⌄</span>
          </button>
          <span class="filter-rule"></span>
          <button type="button" data-action="filter-open" data-filter="status">
            <span>${escapeHtml(state.status)}</span>
            <span class="filter-arrow ${open === "status" ? "up" : ""}">⌄</span>
          </button>
        </div>
        ${
          open
            ? `<div class="filter-options">${options
                .map(
                  (option) => `
                    <button type="button" data-action="filter-select" data-filter="${open}" data-value="${option}" class="${option === current ? "is-selected" : ""}">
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

  function featuredMedia(note) {
    return `
      <div class="featured-media" aria-label="视觉笔记预览">
        <span class="sheet sheet-back"></span>
        <span class="sheet sheet-middle"></span>
        <span class="sheet sheet-front">
          <strong>${escapeHtml(note.tag)}</strong>
          <p>论据 → 结论，中间缺了什么？</p>
          <span class="sheet-mark"></span>
        </span>
        <span class="media-count">${note.mediaCount}</span>
      </div>`;
  }

  function mediaThumb(note) {
    return `<span class="media-thumb ${note.mediaType === "视频" ? "video" : ""}" aria-label="${escapeHtml(note.mediaType)}">${
      note.mediaType === "视频" ? "" : icon("image", 20)
    }</span>`;
  }

  function noteMeta(note) {
    return `
      <div class="note-card-head">
        <span class="subject-label ${subjectTone(note.subject)}">${escapeHtml(note.subject)}</span>
        <span class="publish-label ${publishClass(note.status)}">${escapeHtml(note.status)}</span>
        <time>${escapeHtml(note.date)}</time>
      </div>`;
  }

  function cardFooter(note) {
    return `
      <div class="note-card-footer">
        <span>${escapeHtml(note.tag)}</span>
        <span>${icon("clock", 13)}${escapeHtml(note.readTime)}</span>
        <span>${icon(note.mediaType === "视频" ? "video" : "image", 13)}${note.mediaCount} 个媒体</span>
        <span class="card-chevron">${icon("chevron", 14)}</span>
      </div>`;
  }

  function noteEntry(note, featured, index) {
    if (featured) {
      return `
        <button type="button" class="note-card is-featured" style="--item-index:${index}" data-action="open-note" data-note-id="${note.id}">
          <span class="featured-flag"></span>
          <div class="featured-head">
            ${noteMeta(note)}
            <h3>${escapeHtml(note.title)}</h3>
            <span class="note-card-summary">${escapeHtml(note.summary)}</span>
          </div>
          ${featuredMedia(note)}
          ${cardFooter(note)}
        </button>`;
    }
    return `
      <button type="button" class="note-card" style="--item-index:${index}" data-action="open-note" data-note-id="${note.id}">
        ${noteMeta(note)}
        <div class="note-card-main">
          <div class="note-card-copy">
            <h3>${escapeHtml(note.title)}</h3>
            <span class="note-card-summary">${escapeHtml(note.summary)}</span>
          </div>
          ${note.mediaCount > 0 ? mediaThumb(note) : ""}
        </div>
        ${cardFooter(note)}
      </button>`;
  }

  function notesFeed() {
    const notes = filteredNotes();
    if (!notes.length) {
      return `
        <div class="empty-state">
          ${icon("search", 28)}
          <strong>没有符合条件的笔记</strong>
          <p>换一个科目、状态或关键词</p>
        </div>`;
    }
    return `
      <section class="notes-feed" data-screen-label="笔记列表">
        <div class="feed-heading">
          <h2>最近笔记</h2>
          <span>${notes.length} 篇</span>
        </div>
        <div class="notes-grid">
          ${notes.map((note, index) => noteEntry(note, index === 0 && note.featured, index)).join("")}
        </div>
      </section>`;
  }

  function notesScreen() {
    return `
      <div class="notes-screen" data-screen-label="笔记">
        <header class="app-header">
          <div class="app-header-row">
            <div class="app-title">
              <h1>你今天又进步了一点点</h1>
              <p>12 月 12 日，周六</p>
            </div>
            <button type="button" class="icon-button" data-action="toggle-search" aria-label="搜索">${icon("search", 22)}</button>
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
        <div class="scroll-view">
          <div class="notes-content">
            ${weekOverview()}
            ${filterBar()}
            ${notesFeed()}
          </div>
        </div>
        <button type="button" class="add-note-button" data-action="open-upload" aria-label="上传笔记">${icon("plus", 26, 1.8)}</button>
        ${bottomNav()}
      </div>`;
  }

  function mediaPage(note, slide) {
    if (slide === 1) {
      return `
        <div class="media-stage is-quote">
          <div class="notebook-page">
            <span class="page-tab">摘录</span>
            <div class="page-copy">
              <strong>“先找结论，再看论据到结论之间缺了什么。”</strong>
              <span>这次重做时留下的判断顺序</span>
            </div>
          </div>
        </div>`;
    }
    if (slide === 2) {
      return `
        <div class="media-stage is-video">
          <div class="notebook-page">
            <span class="page-tab">视频</span>
            <div class="page-copy">
              <button type="button" class="large-play" data-action="play-video" aria-label="播放视频"><span></span></button>
              <strong>重做削弱题的两步</strong>
              <span>00:42</span>
            </div>
          </div>
        </div>`;
    }
    return `
      <div class="media-stage">
        <button type="button" class="notebook-page" data-action="open-media" aria-label="查看笔记图片">
          <span class="page-tab">${escapeHtml(note.tag)}</span>
          <span class="page-copy">
            <strong>${escapeHtml(note.title)}</strong>
            <span>${escapeHtml(note.summary)}</span>
          </span>
          <span class="page-mark"></span>
        </button>
      </div>`;
  }

  function mediaFullscreen(note) {
    return `
      <div class="media-fullscreen" data-screen-label="图片全屏">
        <button type="button" class="fullscreen-close" data-action="close-media" aria-label="关闭">${icon("close", 23)}</button>
        <div class="fullscreen-page">
          <span class="page-tab">${escapeHtml(note.tag)}</span>
          <span class="page-copy">
            <strong>${escapeHtml(note.title)}</strong>
            <span>${escapeHtml(note.summary)}</span>
          </span>
          <span class="page-mark"></span>
        </div>
      </div>`;
  }

  function detailScreen() {
    const note = selectedNote();
    const slides = Math.min(3, Math.max(1, note.mediaCount || 1));
    const slide = Math.min(state.slide, slides - 1);
    return `
      <div class="detail-screen" data-screen-label="笔记详情">
        <header class="detail-header">
          <button type="button" class="icon-button" data-action="back" aria-label="返回">${icon("back", 23)}</button>
          <span>你今天又进步了一点点</span>
          <span></span>
        </header>
        <div class="detail-content">
          <div style="position:relative">
            ${mediaPage(note, slide)}
            ${
              slides > 1
                ? `<div class="media-dots">${Array.from({ length: slides })
                    .map((_, index) => `<button type="button" data-action="slide" data-index="${index}" class="${slide === index ? "is-active" : ""}" aria-label="第 ${index + 1} 页"></button>`)
                    .join("")}</div>`
                : ""
            }
          </div>
          <article class="article">
            <div class="article-meta">
              <span>${escapeHtml(note.subject)}</span>
              <span>${escapeHtml(note.date)}</span>
            </div>
            <h1>${escapeHtml(note.title)}</h1>
            <p class="article-lead">${escapeHtml(note.summary)}</p>
            <div class="article-divider"></div>
            <div class="article-body">
              ${DATA.detail.paragraphs.map((p) => `<p>${escapeHtml(p)}</p>`).join("")}
            </div>
            <div class="article-end">${escapeHtml(note.tag)} · 今日复盘</div>
          </article>
        </div>
        ${state.fullMedia ? mediaFullscreen(note) : ""}
      </div>`;
  }

  function editorSheet() {
    return `
      <div class="sheet-layer" data-action="close-upload">
        <section class="editor-sheet" data-stop="true" data-screen-label="上传笔记">
          <div class="sheet-grabber"></div>
          <div class="sheet-heading">
            <h2>上传笔记</h2>
            <button type="button" class="icon-button" data-action="close-upload" aria-label="关闭">${icon("close", 20)}</button>
          </div>
          <label class="field-label" for="upload-title">标题</label>
          <input id="upload-title" class="line-input" value="${escapeHtml(state.upload.title)}" placeholder="请输入笔记标题">
          <label class="field-label">科目</label>
          <div class="subject-choice">
            <button type="button" data-action="upload-subject" data-value="行测" class="${state.upload.subject === "行测" ? "is-active" : ""}">行测</button>
            <button type="button" data-action="upload-subject" data-value="申论" class="${state.upload.subject === "申论" ? "is-active" : ""}">申论</button>
          </div>
          <label class="field-label" for="upload-content">正文</label>
          <textarea id="upload-content" class="line-textarea" placeholder="记录笔记内容（可选）">${escapeHtml(state.upload.content)}</textarea>
          <label class="field-label">图片 / 视频</label>
          <div class="attach-actions">
            <button type="button" data-action="attach" data-file-type="image">${icon("image", 17)}选择图片</button>
            <button type="button" data-action="attach" data-file-type="video">${icon("video", 17)}选择视频</button>
          </div>
          <p class="helper-text">支持 JPG、PNG、GIF、WebP、MP4、WebM，单个文件不超过 100MB</p>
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
          <div class="sheet-actions">
            <button type="button" class="text-button" data-action="close-upload">取消</button>
            <button type="button" class="secondary-button" data-action="save-note" data-status="草稿">草稿</button>
            <button type="button" class="primary-button" data-action="save-note" data-status="已发布">发布</button>
          </div>
        </section>
      </div>`;
  }

  function logoutDialog() {
    return `
      <div class="confirm-layer" data-action="close-logout">
        <div class="confirm-dialog" data-stop="true" data-screen-label="退出登录">
          <h2>确认退出登录</h2>
          <p>这是交互原型，不会影响真实账号。</p>
          <div class="confirm-actions">
            <button type="button" class="secondary-button" data-action="close-logout">取消</button>
            <button type="button" class="primary-button" data-action="confirm-logout">退出登录</button>
          </div>
        </div>
      </div>`;
  }

  function settingsRow(title, value, key, isSwitch = false) {
    return `
      <button type="button" class="settings-row" data-action="setting" data-key="${key}">
        <span>${title}</span>
        <span class="settings-value">${isSwitch ? `<i class="switch-small ${value ? "is-on" : ""}"></i>` : escapeHtml(value)}</span>
      </button>`;
  }

  function mineScreen() {
    const themeNames = ["默认主题", "海盐主题", "深夜主题"];
    const languages = ["跟随系统", "简体中文", "English"];
    return `
      <div class="mine-screen" data-screen-label="我的">
        <header class="mine-header">
          <div class="profile-row">
            <span class="avatar-initial">A</span>
            <div>
              <h1>${escapeHtml(DATA.user.name)}</h1>
              <p>${escapeHtml(DATA.user.subtitle)}</p>
            </div>
          </div>
        </header>
        <div class="mine-content">
          <section class="settings-block">
            ${settingsRow("切换主题", themeNames[state.settings.theme], "theme")}
            ${settingsRow("语言切换", languages[state.settings.language], "language")}
            ${settingsRow("震动反馈", state.settings.vibration, "vibration", true)}
            ${settingsRow("强制全屏详情", state.settings.fullscreen, "fullscreen", true)}
            ${settingsRow("灰度模式", state.settings.grey, "grey", true)}
          </section>
          <section class="settings-block">
            <span class="settings-label">应用</span>
            ${settingsRow("检测更新", "1.7.0", "update")}
            ${settingsRow("关于", "进步笔记", "about")}
          </section>
          <button type="button" class="logout-button" data-action="open-logout">退出登录</button>
        </div>
        ${bottomNav()}
      </div>`;
  }

  function render() {
    const theme = ["paper", "tide", "night"][state.settings.theme] || "paper";
    root.dataset.theme = theme;
    const content =
      state.view === "detail" ? detailScreen() : state.tab === "mine" ? mineScreen() : notesScreen();
    root.innerHTML = `
      ${content}
      ${state.uploadOpen ? editorSheet() : ""}
      ${state.logoutOpen ? logoutDialog() : ""}
      ${state.toast ? `<div class="toast">${escapeHtml(state.toast)}</div>` : ""}
    `;
    const search = document.getElementById("search-input");
    if (search && state.searchOpen) {
      search.focus();
      search.setSelectionRange(search.value.length, search.value.length);
    }
  }

  function addNote(status) {
    if (!state.upload.title.trim()) {
      state.upload.error = "请输入笔记标题";
      render();
      return;
    }
    state.notes.unshift({
      id: `note-${Date.now()}`,
      title: state.upload.title.trim(),
      subject: state.upload.subject,
      status,
      summary: state.upload.content.trim() || "这次只留下了标题，正文还可以继续补充。",
      date: "刚刚",
      tag: state.upload.subject === "申论" ? "申论表达" : "今日练习",
      readTime: "1 分钟",
      mediaCount: state.upload.files.length,
      mediaType: state.upload.files.some((file) => file.type === "video") ? "视频" : "图文",
      tone: state.upload.subject === "申论" ? "green" : "red",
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
    } else if (action === "filter-open") {
      state.filterOpen = state.filterOpen === actionEl.dataset.filter ? "" : actionEl.dataset.filter;
      render();
    } else if (action === "filter-select") {
      if (actionEl.dataset.filter === "subject") state.subject = actionEl.dataset.value;
      if (actionEl.dataset.filter === "status") state.status = actionEl.dataset.value;
      state.filterOpen = "";
      render();
    } else if (action === "open-note") {
      state.detailId = actionEl.dataset.noteId;
      state.view = "detail";
      state.slide = 0;
      state.fullMedia = false;
      render();
    } else if (action === "back") {
      state.view = "list";
      state.detailId = null;
      state.fullMedia = false;
      render();
    } else if (action === "slide") {
      state.slide = Number(actionEl.dataset.index);
      render();
    } else if (action === "open-media") {
      state.fullMedia = true;
      render();
    } else if (action === "close-media") {
      state.fullMedia = false;
      render();
    } else if (action === "play-video") {
      showToast("视频全屏播放为原型演示");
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
      const count = state.upload.files.length + 1;
      state.upload.files.push({
        type: actionEl.dataset.fileType,
        name: actionEl.dataset.fileType === "video" ? `复盘片段${count}.mp4` : `题目截图${count}.png`,
      });
      render();
    } else if (action === "remove-file") {
      state.upload.files.splice(Number(actionEl.dataset.index), 1);
      render();
    } else if (action === "save-note") {
      addNote(actionEl.dataset.status);
    } else if (action === "setting") {
      const key = actionEl.dataset.key;
      if (key === "theme") {
        state.settings.theme = (state.settings.theme + 1) % 3;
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
        showToast("已经是当前最新版本");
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

  document.addEventListener("keydown", (event) => {
    if (event.key !== "Escape") return;
    state.filterOpen = "";
    state.searchOpen = false;
    state.uploadOpen = false;
    state.logoutOpen = false;
    state.fullMedia = false;
    render();
  });

  render();
})();
