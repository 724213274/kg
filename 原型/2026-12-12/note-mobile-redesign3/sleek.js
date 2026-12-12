(() => {
  "use strict";

  const STORAGE_KEY = "progress-note-sleek-prototype-v1";
  const MAX_FILE_SIZE = 100 * 1024 * 1024;
  const asset = (name) => `./assets/${name}`;

  const initialNotes = [
    {
      id: "featured-governance",
      title: "城乡基层治理的申论结构与对策要点",
      subject: "申论",
      status: "已发布",
      summary:
        "以“总—分—总”组织大作文与小作文，归纳概括题先抓关键词，再按“问题—原因—对策”提出措施。附常见材料题的段落模板。",
      date: "今天 21:40",
      featured: true,
      media: [
        { type: "image", src: asset("note-detail-1.png"), alt: "资料分析表格笔记" },
        { type: "image", src: asset("note-detail-2.png"), alt: "申论提纲笔记" },
        { type: "video", src: asset("note-detail-3.png"), alt: "复盘视频封面" },
      ],
      bodyHtml: `
        <p>申论大作文的核心是“立意明确、结构清晰”。以城乡基层治理为题时，开头可以用材料中的一个具体场景切入，点出<u>“精准”与“温度”并举</u>的基本判断，再用一句话亮明全文观点。</p>
        <p>中间部分建议采用“分论点并列”的写法。第一层写<u>信息线上化</u>，关注数据共享与事项办理减负；第二层写<u>服务网格化</u>，强调网格员与居民的日常联系；第三层写<u>居民参与制度化</u>，说明议事协商和监督机制如何落地。</p>
        <p>每个分论点按“问题—原因—对策”展开。问题要用材料中的数字或事例支撑，例如“某街道三类事项平均办理时长约 7 个工作日”；原因控制在两点以内；对策要可操作，避免空泛口号。</p>
        <p>结尾回到总论点，落在群众感受上：治理的成效，最终要体现在<u>“急难愁盼”能否及时回应</u>。一句收束即可，不必再列新的措施。</p>
        <p>复习时可以把本文结构抄成三行提纲：总—分—总，每个分论点配一个关键词，考场上按提纲补充材料即可。</p>
      `,
    },
    {
      id: "data-growth",
      title: "资料分析：增长率与比重的速算技巧",
      subject: "行测",
      status: "已发布",
      summary:
        "把“同比增长率”换成“基期乘以增速”，比重题用“部分占比的倍数差”估算，逐题记录换算口诀与易错选项。",
      date: "昨天",
      media: [
        { type: "image", src: asset("note-detail-1.png"), alt: "资料分析表格" },
        { type: "image", src: asset("note-detail-3.png"), alt: "资料分析公式" },
      ],
      bodyText:
        "资料分析的提速不是跳步，而是把常见关系变成稳定的条件反射。\n\n增长率题先判断基期与现期，再决定用直除还是拆分；比重变化题优先比较分子增速与分母增速。\n\n复盘时不要只记录正确答案，要把当时犹豫的选项和换算路径一起写下来。",
    },
    {
      id: "language-cohesion",
      title: "言语理解：语句衔接的三类标志词",
      subject: "行测",
      status: "草稿",
      summary:
        "转折、递进与因果三类关联词的识别方法，配合段落首句与尾句判断，整理近五年真题中的高频搭配。",
      date: "5月12日",
      media: [{ type: "video", src: asset("note-detail-3.png"), alt: "语句衔接复盘视频" }],
      bodyText:
        "语句衔接先看位置，再看逻辑。\n\n段首通常承担总起或转折，段中强调递进与解释，段尾负责归纳和呼应。\n\n标志词只是入口，最终仍要回到整段话题是否一致、主语是否连贯。",
    },
    {
      id: "notice-writing",
      title: "小作文：通知类公文的格式与措辞",
      subject: "申论",
      status: "草稿",
      summary:
        "标题、称谓、正文、落款四部分的常见写法，结合“请示”“通知”两类题目，列出提醒语与时间表述规范。",
      date: "5月10日",
      media: [{ type: "image", src: asset("note-detail-2.png"), alt: "公文提纲" }],
      bodyText:
        "通知类公文要先把事项说清楚，再补执行要求。\n\n正文通常按背景、事项、要求展开，时间、地点、对象必须具体。\n\n语气以明确、克制为准，避免口语化表达和过度修饰。",
    },
    {
      id: "figure-reasoning",
      title: "判断推理：图形类规律的分组思路",
      subject: "行测",
      status: "已发布",
      summary:
        "按位置、数量、属性三条线分组，先找唯一变化的一条线，再用排除法缩小选项，附八道典型例题的解题顺序。",
      date: "5月8日",
      media: [
        { type: "image", src: asset("note-detail-1.png"), alt: "图形推理笔记" },
        { type: "video", src: asset("note-detail-3.png"), alt: "图形推理复盘视频" },
      ],
      bodyText:
        "图形推理先扫全局，再找局部。\n\n位置变化看平移、旋转和翻转；数量变化看点线面与封闭区域；属性变化看对称、曲直和开闭。\n\n当一条规律无法解释全部图形时，及时换观察维度，不在一处反复消耗。",
    },
  ];

  const defaultSettings = {
    dark: false,
    language: "简体中文",
    vibration: true,
    fullscreen: false,
    grayscale: false,
  };

  const els = {
    shell: document.querySelector("#app-shell"),
    views: {
      list: document.querySelector("#view-list"),
      detail: document.querySelector("#view-detail"),
      profile: document.querySelector("#view-profile"),
    },
    feed: document.querySelector("#note-feed"),
    empty: document.querySelector("#note-empty"),
    noteTotal: document.querySelector("#note-total"),
    searchToggle: document.querySelector("#search-toggle"),
    searchDrawer: document.querySelector("#search-drawer"),
    searchInput: document.querySelector("#note-search"),
    searchClose: document.querySelector("#search-close"),
    filterStack: document.querySelector("#filter-stack"),
    detailCarousel: document.querySelector("#detail-carousel"),
    detailPagination: document.querySelector("#detail-pagination"),
    detailSubject: document.querySelector("#detail-subject"),
    detailDate: document.querySelector("#detail-date"),
    detailTitle: document.querySelector("#detail-title"),
    detailBody: document.querySelector("#detail-body"),
    detailBack: document.querySelector("#detail-back"),
    tabBar: document.querySelector("#tab-bar"),
    openUpload: document.querySelector("#open-upload"),
    uploadSheet: document.querySelector("#upload-sheet"),
    uploadClose: document.querySelector("#upload-close"),
    uploadCancel: document.querySelector("#upload-cancel"),
    uploadTitle: document.querySelector("#upload-title"),
    uploadBody: document.querySelector("#upload-body"),
    bodyCount: document.querySelector("#body-count"),
    titleError: document.querySelector("#title-error"),
    uploadForm: document.querySelector("#upload-form"),
    pickImage: document.querySelector("#pick-image"),
    pickVideo: document.querySelector("#pick-video"),
    imageInput: document.querySelector("#image-input"),
    videoInput: document.querySelector("#video-input"),
    attachmentList: document.querySelector("#attachment-list"),
    saveDraft: document.querySelector("#save-draft"),
    publishNote: document.querySelector("#publish-note"),
    logoutOverlay: document.querySelector("#logout-overlay"),
    logoutOpen: document.querySelector("#logout-open"),
    logoutCancel: document.querySelector("#logout-cancel"),
    logoutConfirm: document.querySelector("#logout-confirm"),
    loginOverlay: document.querySelector("#login-overlay"),
    loginAgain: document.querySelector("#login-again"),
    lightbox: document.querySelector("#image-lightbox"),
    lightboxImage: document.querySelector("#lightbox-image"),
    lightboxClose: document.querySelector("#lightbox-close"),
    videoModal: document.querySelector("#video-modal"),
    videoClose: document.querySelector("#video-close"),
    videoPlay: document.querySelector("#video-play"),
    videoProgress: document.querySelector("#video-progress"),
    videoTime: document.querySelector("#video-time"),
    themeRow: document.querySelector("#theme-row"),
    themeSwitch: document.querySelector("#theme-switch"),
    languageRow: document.querySelector("#language-row"),
    languageLabel: document.querySelector("#language-label"),
    vibrationRow: document.querySelector("#vibration-row"),
    vibrationSwitch: document.querySelector("#vibration-switch"),
    fullscreenRow: document.querySelector("#fullscreen-row"),
    fullscreenSwitch: document.querySelector("#fullscreen-switch"),
    grayscaleRow: document.querySelector("#grayscale-row"),
    grayscaleSwitch: document.querySelector("#grayscale-switch"),
    updateRow: document.querySelector("#update-row"),
    aboutRow: document.querySelector("#about-row"),
    toast: document.querySelector("#toast"),
  };

  const readStore = () => {
    try {
      const saved = JSON.parse(localStorage.getItem(STORAGE_KEY) || "null");
      if (!saved || !Array.isArray(saved.notes)) return null;
      return saved;
    } catch {
      return null;
    }
  };

  const savedStore = readStore();
  const state = {
    notes: savedStore?.notes || initialNotes,
    settings: { ...defaultSettings, ...(savedStore?.settings || {}) },
    baseTotal: savedStore?.baseTotal || 126,
    filters: { subject: "全部", status: "全部", keyword: "" },
    activeView: "list",
    detailNote: null,
    detailIndex: 0,
    uploadSubject: "申论",
    attachments: [],
    videoTimer: null,
    videoSeconds: 0,
    videoPlaying: false,
    toastTimer: null,
  };

  const escapeHtml = (value) =>
    String(value)
      .replaceAll("&", "&amp;")
      .replaceAll("<", "&lt;")
      .replaceAll(">", "&gt;")
      .replaceAll('"', "&quot;")
      .replaceAll("'", "&#039;");

  const escapeAttr = escapeHtml;

  const paragraphsToHtml = (text) =>
    String(text || "")
      .split(/\n{2,}/)
      .map((paragraph) => paragraph.trim())
      .filter(Boolean)
      .map((paragraph) => `<p>${escapeHtml(paragraph).replaceAll("\n", "<br />")}</p>`)
      .join("");

  const summarize = (text) => {
    const compact = String(text || "").replace(/\s+/g, " ").trim();
    return compact.length > 84 ? `${compact.slice(0, 84)}…` : compact;
  };

  const persist = () => {
    try {
      const serializableNotes = state.notes.map((note) => ({
        ...note,
        media: (note.media || []).map((item) =>
          item.src?.startsWith("blob:")
            ? { type: item.type, src: item.type === "video" ? asset("note-detail-3.png") : asset("note-detail-1.png"), alt: item.alt }
            : item,
        ),
      }));
      localStorage.setItem(
        STORAGE_KEY,
        JSON.stringify({
          notes: serializableNotes,
          settings: state.settings,
          baseTotal: state.baseTotal,
        }),
      );
    } catch {
      // The prototype remains usable when storage is unavailable.
    }
  };

  const showToast = (message) => {
    window.clearTimeout(state.toastTimer);
    els.toast.textContent = message;
    els.toast.classList.add("is-visible");
    state.toastTimer = window.setTimeout(() => els.toast.classList.remove("is-visible"), 1900);
  };

  const haptic = () => {
    if (state.settings.vibration && navigator.vibrate) navigator.vibrate(12);
  };

  const filteredNotes = () => {
    const keyword = state.filters.keyword.trim().toLowerCase();
    return state.notes.filter((note) => {
      const subjectOk = state.filters.subject === "全部" || note.subject === state.filters.subject;
      const statusOk = state.filters.status === "全部" || note.status === state.filters.status;
      const haystack = `${note.title} ${note.summary} ${note.bodyText || ""}`.toLowerCase();
      const keywordOk = !keyword || haystack.includes(keyword);
      return subjectOk && statusOk && keywordOk;
    });
  };

  const mediaCaption = (note) => {
    const images = (note.media || []).filter((item) => item.type === "image").length;
    const videos = (note.media || []).filter((item) => item.type === "video").length;
    const pieces = [];
    if (images) pieces.push(`${images} 图`);
    if (videos) pieces.push(`${videos} 视频`);
    return pieces.length ? pieces.join(" ") : "纯文字";
  };

  const statusMarkup = (status) =>
    `<span class="status ${status === "已发布" ? "status--published" : "status--draft"}">${escapeHtml(status)}</span>`;

  const labelsMarkup = (note, position = "top") => `
    <div class="note-card__labels${position === "bottom" ? " note-card__labels--bottom" : ""}">
      <span class="subject-label">${escapeHtml(note.subject)}</span>
      ${statusMarkup(note.status)}
    </div>
  `;

  const featuredPreviewMarkup = () => `
    <div class="ruled-preview" aria-hidden="true">
      <p class="ruled-preview__text">
        一、总：<u>城乡基层治理</u>需要“精准”与“温度”并举<br />
        二、分：<u>一是</u>信息线上化，<u>二是</u>服务网格化<br />
        三、分：<u>三是</u>居民参与制度化<br />
        四、总：治理的落点在于回应群众<u>急难愁盼</u>
      </p>
      <svg fill="none" style="left:138px;top:106px" width="120" height="30" viewBox="0 0 120 30" class="ruled-preview__annot" stroke="currentColor" stroke-width="1.5" stroke-linecap="round">
        <path d="M4 22C40 27 80 27 116 21"></path>
      </svg>
      <svg fill="none" style="left:286px;top:6px" width="28" height="28" viewBox="0 0 28 28" class="ruled-preview__annot" stroke="currentColor" stroke-width="1.5" stroke-linecap="round">
        <circle r="11" cx="14" cy="14"></circle>
      </svg>
    </div>
  `;

  const noteCardMarkup = (note, index) => {
    const isFeatured = Boolean(note.featured);
    return `
      <button class="note-card${isFeatured ? " note-card--featured" : ""}" type="button" data-note-id="${escapeAttr(note.id)}" style="--delay:${Math.min(index * 45, 180)}ms">
        ${isFeatured ? featuredPreviewMarkup() : ""}
        <div class="${isFeatured ? "note-card__body" : ""}">
          ${isFeatured ? labelsMarkup(note) : ""}
          <h2 class="note-card__title${isFeatured ? " note-card__title--spaced" : ""}">${escapeHtml(note.title)}</h2>
          <p class="note-card__summary">${escapeHtml(note.summary)}</p>
          ${isFeatured ? "" : labelsMarkup(note, "bottom")}
          <div class="note-card__meta">
            <span>${escapeHtml(mediaCaption(note))}</span>
            <span class="meta-sep">·</span>
            <span class="note-card__time">${escapeHtml(note.date)}</span>
          </div>
        </div>
      </button>
    `;
  };

  const renderNotes = () => {
    const notes = filteredNotes();
    els.feed.innerHTML = notes.map(noteCardMarkup).join("");
    els.empty.hidden = notes.length > 0;
    const userCreated = state.notes.filter((note) => note.createdLocally).length;
    els.noteTotal.textContent = String(state.baseTotal + userCreated);
  };

  const updateFilterButtons = (group, value) => {
    document
      .querySelectorAll(`[data-filter-group="${group}"] .filter-option`)
      .forEach((button) => button.setAttribute("aria-selected", String(button.dataset.value === value)));
  };

  const setView = (viewName) => {
    state.activeView = viewName;
    Object.entries(els.views).forEach(([name, view]) => {
      const active = name === viewName;
      view.classList.toggle("is-active", active);
      view.inert = !active;
    });
    document.querySelectorAll(".tab-bar__item").forEach((button) => {
      const active = button.dataset.tab === viewName;
      button.classList.toggle("is-active", active);
      if (active) button.setAttribute("aria-current", "page");
      else button.removeAttribute("aria-current");
    });
    els.shell.classList.toggle("is-detail", viewName === "detail");
    if (viewName !== "detail") {
      els.views[viewName].scrollTop = 0;
    }
  };

  const openDetail = (noteId) => {
    const note = state.notes.find((item) => item.id === noteId);
    if (!note) return;
    state.detailNote = note;
    state.detailIndex = 0;
    els.detailSubject.textContent = note.subject;
    els.detailDate.textContent = note.date;
    els.detailTitle.textContent = note.title;
    els.detailBody.innerHTML = note.bodyHtml || paragraphsToHtml(note.bodyText || note.summary);
    els.detailCarousel.innerHTML = (note.media || [])
      .map((media, index) => {
        if (media.type === "video") {
          return `
            <figure class="media-slide">
              <img src="${escapeAttr(media.src)}" alt="${escapeAttr(media.alt || "笔记视频")}" />
              <button class="video-slide-play" type="button" data-open-video="${index}" aria-label="播放视频">
                <svg viewBox="0 0 256 256" aria-hidden="true"><path d="M240 128a15.74 15.74 0 0 1-7.6 13.51L88.32 229.65a16 16 0 0 1-16.2.3A15.86 15.86 0 0 1 64 216.13V39.87a15.86 15.86 0 0 1 8.12-13.82 16 16 0 0 1 16.2.3l144.08 88.14A15.74 15.74 0 0 1 240 128" /></svg>
              </button>
              <span class="media-slide__tag">视频 · 00:42</span>
            </figure>
          `;
        }
        return `
          <figure class="media-slide">
            <img src="${escapeAttr(media.src)}" alt="${escapeAttr(media.alt || "笔记图片")}" />
            <button class="media-slide__open" type="button" data-open-image="${index}" aria-label="查看大图"></button>
          </figure>
        `;
      })
      .join("");
    els.detailPagination.innerHTML = (note.media || [])
      .map(
        (_, index) =>
          `<button class="media-dot${index === 0 ? " is-active" : ""}" type="button" data-media-dot="${index}" aria-label="第 ${index + 1} 张"></button>`,
      )
      .join("");
    els.views.detail.scrollTop = 0;
    setView("detail");
  };

  const openUpload = () => {
    els.shell.classList.add("is-uploading");
    els.uploadSheet.classList.add("is-open");
    els.uploadSheet.inert = false;
    resetUploadForm();
    window.setTimeout(() => els.uploadTitle.focus({ preventScroll: true }), 260);
  };

  const closeUpload = () => {
    els.shell.classList.remove("is-uploading");
    els.uploadSheet.classList.remove("is-open");
    els.uploadSheet.inert = true;
  };

  const clearAttachmentUrls = () => {
    state.attachments.forEach((item) => {
      if (item.url?.startsWith("blob:")) URL.revokeObjectURL(item.url);
    });
    state.attachments = [];
  };

  const resetUploadForm = () => {
    clearAttachmentUrls();
    els.uploadTitle.value = "";
    els.uploadBody.value = "";
    els.bodyCount.textContent = "0";
    els.titleError.hidden = true;
    els.uploadTitle.closest(".form-group").classList.remove("is-invalid");
    state.uploadSubject = "申论";
    document.querySelectorAll(".subject-tab").forEach((button) => {
      const active = button.dataset.subject === "申论";
      button.classList.toggle("is-active", active);
      button.setAttribute("aria-selected", String(active));
    });
    renderAttachments();
  };

  const renderAttachments = () => {
    els.attachmentList.innerHTML = state.attachments
      .map(
        (item, index) => `
          <span class="attachment-chip">
            <span>${item.type === "video" ? "视频" : "图片"} · ${escapeHtml(item.name)}</span>
            <button type="button" data-remove-attachment="${index}" aria-label="移除附件">×</button>
          </span>
        `,
      )
      .join("");
  };

  const addAttachment = (file, type) => {
    if (!file) return;
    if (file.size > MAX_FILE_SIZE) {
      showToast("单个文件不能超过 100MB");
      return;
    }
    state.attachments.push({
      type,
      name: file.name,
      url: URL.createObjectURL(file),
    });
    renderAttachments();
    haptic();
    showToast(type === "video" ? "视频已添加" : "图片已添加");
  };

  const saveNote = (status) => {
    const title = els.uploadTitle.value.trim();
    if (status === "已发布" && !title) {
      els.titleError.hidden = false;
      els.uploadTitle.closest(".form-group").classList.add("is-invalid");
      els.uploadTitle.focus();
      haptic();
      return;
    }

    const body = els.uploadBody.value.trim();
    const finalTitle = title || "未命名学习笔记";
    const media = state.attachments.length
      ? state.attachments.map((item) => ({
          type: item.type,
          src: item.url,
          alt: item.name,
        }))
      : [{ type: "image", src: asset("note-detail-1.png"), alt: "默认笔记图片" }];

    state.notes.unshift({
      id: `local-${Date.now()}`,
      title: finalTitle,
      subject: state.uploadSubject,
      status,
      summary: summarize(body) || "刚刚记录的一条学习笔记。",
      date: "刚刚",
      media,
      bodyText: body || "这条笔记还没有正文，稍后继续补充。",
      createdLocally: true,
    });
    persist();
    closeUpload();
    state.filters = { subject: "全部", status: "全部", keyword: "" };
    updateFilterButtons("subject", "全部");
    updateFilterButtons("status", "全部");
    els.searchInput.value = "";
    renderNotes();
    setView("list");
    showToast(status === "草稿" ? "草稿已保存" : "笔记已发布");
    haptic();
  };

  const setSwitch = (element, checked) => element.setAttribute("aria-checked", String(checked));

  const applySettings = () => {
    els.shell.classList.toggle("is-dark", state.settings.dark);
    els.shell.classList.toggle("is-grayscale", state.settings.grayscale);
    setSwitch(els.themeSwitch, state.settings.dark);
    setSwitch(els.vibrationSwitch, state.settings.vibration);
    setSwitch(els.fullscreenSwitch, state.settings.fullscreen);
    setSwitch(els.grayscaleSwitch, state.settings.grayscale);
    els.languageLabel.textContent = state.settings.language;
  };

  const toggleSetting = (key, message) => {
    state.settings[key] = !state.settings[key];
    applySettings();
    persist();
    haptic();
    showToast(message);
  };

  const openOverlay = (element) => {
    element.classList.add("is-open");
    element.inert = false;
  };

  const closeOverlay = (element) => {
    element.classList.remove("is-open");
    element.inert = true;
  };

  const openImage = (index) => {
    const media = state.detailNote?.media?.[index];
    if (!media) return;
    els.lightboxImage.src = media.src;
    els.lightboxImage.alt = media.alt || "笔记图片大图";
    openOverlay(els.lightbox);
  };

  const resetVideo = () => {
    window.clearInterval(state.videoTimer);
    state.videoTimer = null;
    state.videoSeconds = 0;
    state.videoPlaying = false;
    els.videoProgress.style.width = "0%";
    els.videoTime.textContent = "00:00";
    els.videoPlay.classList.remove("is-playing");
    els.videoPlay.setAttribute("aria-label", "播放视频");
    els.videoPlay.innerHTML =
      '<svg viewBox="0 0 256 256" aria-hidden="true"><path d="M240 128a15.74 15.74 0 0 1-7.6 13.51L88.32 229.65a16 16 0 0 1-16.2.3A15.86 15.86 0 0 1 64 216.13V39.87a15.86 15.86 0 0 1 8.12-13.82 16 16 0 0 1 16.2.3l144.08 88.14A15.74 15.74 0 0 1 240 128" /></svg>';
  };

  const closeVideo = () => {
    closeOverlay(els.videoModal);
    resetVideo();
  };

  const toggleVideo = () => {
    haptic();
    if (state.videoPlaying) {
      state.videoPlaying = false;
      window.clearInterval(state.videoTimer);
      state.videoTimer = null;
      els.videoPlay.classList.remove("is-playing");
      els.videoPlay.setAttribute("aria-label", "继续播放视频");
      els.videoPlay.innerHTML = '<span style="font-size:18px;font-weight:700;line-height:1">Ⅱ</span>';
      return;
    }

    state.videoPlaying = true;
    els.videoPlay.classList.add("is-playing");
    els.videoPlay.setAttribute("aria-label", "暂停视频");
    els.videoPlay.innerHTML = '<span style="font-size:18px;font-weight:700;line-height:1">Ⅱ</span>';
    state.videoTimer = window.setInterval(() => {
      state.videoSeconds = Math.min(42, state.videoSeconds + 1);
      const percent = (state.videoSeconds / 42) * 100;
      els.videoProgress.style.width = `${percent}%`;
      const seconds = String(state.videoSeconds).padStart(2, "0");
      els.videoTime.textContent = `00:${seconds}`;
      if (state.videoSeconds >= 42) resetVideo();
    }, 1000);
  };

  const openVideo = () => {
    state.videoSeconds = 0;
    els.videoProgress.style.width = "0%";
    els.videoTime.textContent = "00:00";
    openOverlay(els.videoModal);
    window.setTimeout(() => {
      if (!state.videoPlaying) toggleVideo();
    }, 180);
  };

  const updateMediaDots = () => {
    const width = els.detailCarousel.clientWidth || 1;
    const index = Math.round(els.detailCarousel.scrollLeft / width);
    state.detailIndex = index;
    els.detailPagination.querySelectorAll(".media-dot").forEach((dot, dotIndex) => {
      dot.classList.toggle("is-active", dotIndex === index);
    });
  };

  const scrollToMedia = (index) => {
    const width = els.detailCarousel.clientWidth || 1;
    els.detailCarousel.scrollTo({ left: width * index, behavior: "smooth" });
  };

  const enableCarouselDrag = () => {
    let dragging = false;
    let moved = false;
    let startX = 0;
    let startScroll = 0;

    els.detailCarousel.addEventListener("pointerdown", (event) => {
      if (event.pointerType !== "mouse") return;
      dragging = true;
      moved = false;
      startX = event.clientX;
      startScroll = els.detailCarousel.scrollLeft;
      els.detailCarousel.setPointerCapture(event.pointerId);
    });

    els.detailCarousel.addEventListener("pointermove", (event) => {
      if (!dragging) return;
      const delta = event.clientX - startX;
      if (Math.abs(delta) > 4) moved = true;
      els.detailCarousel.scrollLeft = startScroll - delta;
    });

    els.detailCarousel.addEventListener("pointerup", (event) => {
      if (!dragging) return;
      dragging = false;
      els.detailCarousel.releasePointerCapture(event.pointerId);
      if (!moved) return;
      els.detailCarousel.dataset.suppressClick = "true";
      window.setTimeout(() => delete els.detailCarousel.dataset.suppressClick, 0);
      const width = els.detailCarousel.clientWidth || 1;
      const index = Math.round(els.detailCarousel.scrollLeft / width);
      scrollToMedia(Math.max(0, Math.min((state.detailNote?.media?.length || 1) - 1, index)));
    });
  };

  const bindEvents = () => {
    els.searchToggle.addEventListener("click", () => {
      const open = !els.searchDrawer.classList.contains("is-open");
      els.searchDrawer.classList.toggle("is-open", open);
      els.searchDrawer.inert = !open;
      els.searchToggle.setAttribute("aria-expanded", String(open));
      if (open) window.setTimeout(() => els.searchInput.focus(), 180);
      else {
        els.searchInput.value = "";
        state.filters.keyword = "";
        renderNotes();
      }
      haptic();
    });

    els.searchClose.addEventListener("click", () => {
      els.searchDrawer.classList.remove("is-open");
      els.searchDrawer.inert = true;
      els.searchToggle.setAttribute("aria-expanded", "false");
      els.searchInput.value = "";
      state.filters.keyword = "";
      renderNotes();
    });

    els.searchInput.addEventListener("input", () => {
      state.filters.keyword = els.searchInput.value;
      renderNotes();
    });

    document.querySelectorAll("[data-filter-group]").forEach((group) => {
      group.addEventListener("click", (event) => {
        const button = event.target.closest(".filter-option");
        if (!button) return;
        const filterGroup = group.dataset.filterGroup;
        state.filters[filterGroup] = button.dataset.value;
        updateFilterButtons(filterGroup, button.dataset.value);
        renderNotes();
        haptic();
      });
    });

    els.feed.addEventListener("click", (event) => {
      const card = event.target.closest("[data-note-id]");
      if (!card) return;
      haptic();
      openDetail(card.dataset.noteId);
    });

    els.detailBack.addEventListener("click", () => {
      setView("list");
      haptic();
    });

    document.querySelectorAll(".tab-bar__item").forEach((button) => {
      button.addEventListener("click", () => {
        setView(button.dataset.tab);
        haptic();
      });
    });

    els.openUpload.addEventListener("click", () => {
      haptic();
      openUpload();
    });

    [els.uploadClose, els.uploadCancel].forEach((button) => {
      button.addEventListener("click", () => {
        closeUpload();
        haptic();
      });
    });

    document.querySelectorAll(".subject-tab").forEach((button) => {
      button.addEventListener("click", () => {
        state.uploadSubject = button.dataset.subject;
        document.querySelectorAll(".subject-tab").forEach((item) => {
          const active = item === button;
          item.classList.toggle("is-active", active);
          item.setAttribute("aria-selected", String(active));
        });
        haptic();
      });
    });

    els.uploadTitle.addEventListener("input", () => {
      if (!els.uploadTitle.value.trim()) return;
      els.titleError.hidden = true;
      els.uploadTitle.closest(".form-group").classList.remove("is-invalid");
    });

    els.uploadBody.addEventListener("input", () => {
      els.bodyCount.textContent = String(els.uploadBody.value.length);
    });

    els.pickImage.addEventListener("click", () => els.imageInput.click());
    els.pickVideo.addEventListener("click", () => els.videoInput.click());
    els.imageInput.addEventListener("change", () => {
      addAttachment(els.imageInput.files?.[0], "image");
      els.imageInput.value = "";
    });
    els.videoInput.addEventListener("change", () => {
      addAttachment(els.videoInput.files?.[0], "video");
      els.videoInput.value = "";
    });

    els.attachmentList.addEventListener("click", (event) => {
      const button = event.target.closest("[data-remove-attachment]");
      if (!button) return;
      const index = Number(button.dataset.removeAttachment);
      const [removed] = state.attachments.splice(index, 1);
      if (removed?.url?.startsWith("blob:")) URL.revokeObjectURL(removed.url);
      renderAttachments();
      haptic();
    });

    els.saveDraft.addEventListener("click", () => saveNote("草稿"));
    els.publishNote.addEventListener("click", () => saveNote("已发布"));
    els.uploadForm.addEventListener("submit", (event) => event.preventDefault());

    els.detailPagination.addEventListener("click", (event) => {
      const dot = event.target.closest("[data-media-dot]");
      if (!dot) return;
      scrollToMedia(Number(dot.dataset.mediaDot));
      haptic();
    });

    els.detailCarousel.addEventListener("scroll", updateMediaDots, { passive: true });
    els.detailCarousel.addEventListener("click", (event) => {
      if (els.detailCarousel.dataset.suppressClick === "true") {
        delete els.detailCarousel.dataset.suppressClick;
        return;
      }
      const imageButton = event.target.closest("[data-open-image]");
      if (imageButton) {
        openImage(Number(imageButton.dataset.openImage));
        haptic();
        return;
      }
      const videoButton = event.target.closest("[data-open-video]");
      if (videoButton) {
        openVideo();
        haptic();
      }
    });

    els.lightboxClose.addEventListener("click", () => closeOverlay(els.lightbox));
    els.lightbox.addEventListener("click", (event) => {
      if (event.target === els.lightbox) closeOverlay(els.lightbox);
    });
    els.videoClose.addEventListener("click", closeVideo);
    els.videoPlay.addEventListener("click", toggleVideo);

    els.themeRow.addEventListener("click", () => toggleSetting("dark", state.settings.dark ? "已切换浅色主题" : "已切换深色主题"));
    els.vibrationRow.addEventListener("click", () => toggleSetting("vibration", state.settings.vibration ? "震动反馈已关闭" : "震动反馈已开启"));
    els.fullscreenRow.addEventListener("click", () => toggleSetting("fullscreen", state.settings.fullscreen ? "已关闭强制全屏详情" : "已开启强制全屏详情"));
    els.grayscaleRow.addEventListener("click", () => toggleSetting("grayscale", state.settings.grayscale ? "灰度模式已关闭" : "灰度模式已开启"));

    els.languageRow.addEventListener("click", () => {
      state.settings.language = state.settings.language === "简体中文" ? "English" : "简体中文";
      applySettings();
      persist();
      haptic();
      showToast(`界面语言：${state.settings.language}`);
    });

    els.updateRow.addEventListener("click", () => showToast("当前已是最新版本 v1.0.0"));
    els.aboutRow.addEventListener("click", () => showToast("进步笔记 · 高保真移动端原型"));

    els.logoutOpen.addEventListener("click", () => openOverlay(els.logoutOverlay));
    els.logoutCancel.addEventListener("click", () => closeOverlay(els.logoutOverlay));
    els.logoutConfirm.addEventListener("click", () => {
      closeOverlay(els.logoutOverlay);
      openOverlay(els.loginOverlay);
      haptic();
    });
    els.loginAgain.addEventListener("click", () => {
      closeOverlay(els.loginOverlay);
      setView("list");
    });

    document.addEventListener("keydown", (event) => {
      if (event.key !== "Escape") return;
      if (els.lightbox.classList.contains("is-open")) closeOverlay(els.lightbox);
      else if (els.videoModal.classList.contains("is-open")) closeVideo();
      else if (els.logoutOverlay.classList.contains("is-open")) closeOverlay(els.logoutOverlay);
      else if (els.loginOverlay.classList.contains("is-open")) closeOverlay(els.loginOverlay);
    });
  };

  applySettings();
  els.searchDrawer.inert = true;
  els.uploadSheet.inert = true;
  els.logoutOverlay.inert = true;
  els.loginOverlay.inert = true;
  els.lightbox.inert = true;
  els.videoModal.inert = true;
  els.views.detail.inert = true;
  els.views.profile.inert = true;
  renderNotes();
  bindEvents();
  enableCarouselDrag();
})();
