const { useEffect, useMemo, useState } = React;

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
    rail: "#d8ded7",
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
    rail: "#253236",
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
    rail: "#d4e2de",
    glow: "rgba(21,63,75,.14)",
  },
};

const SUBJECTS = ["全部科目", "行测", "申论"];
const STATUSES = ["全部状态", "已发布", "草稿"];

function Icon({ name, size = 20, strokeWidth = 1.8 }) {
  const paths = {
    search: <><circle cx="11" cy="11" r="6.5"></circle><path d="M16 16l4 4"></path></>,
    plus: <path d="M12 5v14M5 12h14"></path>,
    back: <path d="M15 5l-7 7 7 7"></path>,
    chevron: <path d="M9 5l7 7-7 7"></path>,
    clock: <><circle cx="12" cy="12" r="8"></circle><path d="M12 7.5V12l3 2"></path></>,
    image: <><rect x="4" y="5" width="16" height="14" rx="2"></rect><circle cx="9" cy="10" r="1.5"></circle><path d="M5 17l4.2-4.2 3.3 3.3 2.3-2.3L19 18"></path></>,
    video: <><rect x="4" y="5" width="16" height="14" rx="2"></rect><path d="M10 9l5 3-5 3z"></path></>,
    note: <><path d="M6 4h12v16H6z"></path><path d="M9 8h6M9 12h6M9 16h4"></path></>,
    user: <><circle cx="12" cy="8" r="3.5"></circle><path d="M5.5 20c.6-4 3-6 6.5-6s5.9 2 6.5 6"></path></>,
    sliders: <><path d="M4 7h16M4 17h16"></path><circle cx="9" cy="7" r="2"></circle><circle cx="15" cy="17" r="2"></circle></>,
    close: <path d="M6 6l12 12M18 6L6 18"></path>,
    arrow: <path d="M5 12h14M14 7l5 5-5 5"></path>,
    edit: <><path d="M5 19l3.5-.8L19 7.7 16.3 5 5.8 15.5z"></path><path d="M14.8 6.5l2.7 2.7"></path></>,
    bookmark: <path d="M7 4h10v16l-5-3-5 3z"></path>,
    check: <path d="M5 12l4 4 10-10"></path>,
    trash: <><path d="M6 7h12M9 7V5h6v2M8 7l.7 13h6.6L16 7"></path></>,
    upload: <><path d="M12 16V5M7.5 9.5L12 5l4.5 4.5"></path><path d="M5 16v3h14v-3"></path></>,
    spark: <><path d="M12 3l1.2 4.1L17 9l-3.8 1.9L12 15l-1.2-4.1L7 9l3.8-1.9z"></path><path d="M18 15l.7 2.3L21 18l-2.3.7L18 21l-.7-2.3L15 18l2.3-.7z"></path></>,
  };
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={strokeWidth}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      {paths[name]}
    </svg>
  );
}

function StatusPill({ status }) {
  const published = status === "已发布";
  return (
    <span className={`status-pill ${published ? "is-published" : "is-draft"}`}>
      <span className="status-dot"></span>
      {status}
    </span>
  );
}

function BottomNav({ active, onChange }) {
  return (
    <nav className="bottom-nav" aria-label="主导航">
      <button className={active === "notes" ? "is-active" : ""} onClick={() => onChange("notes")}>
        <Icon name="note" size={21} />
        <span>笔记</span>
      </button>
      <button className={active === "mine" ? "is-active" : ""} onClick={() => onChange("mine")}>
        <Icon name="user" size={21} />
        <span>我的</span>
      </button>
    </nav>
  );
}

function FilterDock({ subject, status, onSubject, onStatus }) {
  const [open, setOpen] = useState("");
  const options = open === "subject" ? SUBJECTS : STATUSES;
  const current = open === "subject" ? subject : status;
  const select = (value) => {
    if (open === "subject") onSubject(value);
    if (open === "status") onStatus(value);
    setOpen("");
  };
  return (
    <div className="filter-wrap">
      <div className="filter-dock">
        <button onClick={() => setOpen(open === "subject" ? "" : "subject")}>
          <Icon name="note" size={16} />
          <span>{subject}</span>
          <span className={`chevron ${open === "subject" ? "up" : ""}`}>⌄</span>
        </button>
        <span className="filter-divider"></span>
        <button onClick={() => setOpen(open === "status" ? "" : "status")}>
          <Icon name="check" size={16} />
          <span>{status}</span>
          <span className={`chevron ${open === "status" ? "up" : ""}`}>⌄</span>
        </button>
      </div>
      {open && (
        <div className="filter-popover" role="listbox" aria-label="筛选选项">
          {options.map((option) => (
            <button
              key={option}
              className={current === option ? "is-selected" : ""}
              onClick={() => select(option)}
            >
              <span>{option}</span>
              {current === option && <Icon name="check" size={17} />}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}

function NoteCard({ note, radius, showMedia, onOpen }) {
  return (
    <button
      className={`note-card tone-${note.tone}`}
      style={{ "--card-radius": `${radius}px` }}
      onClick={onOpen}
    >
      <span className="card-index">{note.id.slice(-2)}</span>
      <div className="note-card-head">
        <span className="subject-tag">{note.subject}</span>
        <StatusPill status={note.status} />
      </div>
      <h2>{note.title}</h2>
      <p>{note.summary}</p>
      <div className="note-card-meta">
        {showMedia && (
          <span>
            <Icon name={note.mediaType === "视频" ? "video" : "image"} size={15} />
            {note.mediaCount} 个媒体
          </span>
        )}
        <span>
          <Icon name="clock" size={15} />
          {note.date}
        </span>
      </div>
      <span className="card-arrow"><Icon name="arrow" size={16} /></span>
    </button>
  );
}

function SearchPanel({ value, onChange, onClose }) {
  return (
    <div className="search-panel">
      <Icon name="search" size={18} />
      <input
        autoFocus
        value={value}
        onChange={(event) => onChange(event.target.value)}
        placeholder="搜索标题、正文或标签"
      />
      <button onClick={onClose} aria-label="关闭搜索"><Icon name="close" size={18} /></button>
    </div>
  );
}

function NotesScreen({
  notes,
  query,
  searchOpen,
  subject,
  status,
  radius,
  showMedia,
  onQuery,
  onSearchToggle,
  onSubject,
  onStatus,
  onOpen,
  onUpload,
}) {
  const filtered = notes.filter((note) => {
    const subjectMatch = subject === "全部科目" || note.subject === subject;
    const statusMatch = status === "全部状态" || note.status === status;
    const text = `${note.title} ${note.summary} ${note.tag}`.toLowerCase();
    return subjectMatch && statusMatch && text.includes(query.trim().toLowerCase());
  });
  const published = notes.filter((note) => note.status === "已发布").length;

  return (
    <div className="notes-screen">
      <header className="topbar">
        <div>
          <span className="date-kicker">12 月 12 日 · 今日记录</span>
          <h1>你今天又进步了一点点</h1>
        </div>
        <button className="icon-button" onClick={onSearchToggle} aria-label="搜索笔记">
          <Icon name="search" size={22} />
        </button>
      </header>
      {searchOpen && <SearchPanel value={query} onChange={onQuery} onClose={onSearchToggle} />}
      <div className="screen-scroll">
        <div className="notes-content">
          <section className="progress-card">
            <div>
              <span className="progress-label">本周学习脉搏</span>
              <strong>{notes.length} 篇记录</strong>
              <p>{published} 篇已经沉淀为可再次调用的知识。</p>
            </div>
            <div className="progress-ring" style={{ "--progress": `${Math.min(88, published * 22 + 20)}%` }}>
              <span>{Math.min(88, published * 22 + 20)}</span>
              <small>%</small>
            </div>
          </section>

          <FilterDock subject={subject} status={status} onSubject={onSubject} onStatus={onStatus} />

          <div className="list-heading">
            <div>
              <span className="section-kicker">NOTE INDEX</span>
              <h2>最近笔记</h2>
            </div>
            <span>{filtered.length} 条</span>
          </div>

          <div className="note-list">
            {filtered.map((note) => (
              <NoteCard
                key={note.id}
                note={note}
                radius={radius}
                showMedia={showMedia}
                onOpen={() => onOpen(note)}
              />
            ))}
            {filtered.length === 0 && (
              <div className="empty-state">
                <Icon name="search" size={30} />
                <strong>没有找到符合条件的笔记</strong>
                <p>换一个科目、状态或关键词再试。</p>
              </div>
            )}
          </div>
        </div>
      </div>
      <button className="fab-button" onClick={onUpload} aria-label="上传笔记">
        <Icon name="plus" size={28} strokeWidth={2} />
      </button>
    </div>
  );
}

function MediaSlide({ index, note }) {
  if (index === 1) {
    return (
      <div className="media-slide media-quote">
        <span className="media-caption">摘录</span>
        <blockquote>“先判断误差能否被选项吸收，再决定速度。”</blockquote>
        <span className="quote-rule"></span>
      </div>
    );
  }
  if (index === 2) {
    return (
      <div className="media-slide media-video">
        <div className="video-orbit orbit-one"></div>
        <div className="video-orbit orbit-two"></div>
        <button className="media-play" aria-label="播放视频"><span></span></button>
        <div className="video-progress"><span></span></div>
      </div>
    );
  }
  return (
    <div className={`media-slide media-art art-${note.tone}`}>
      <span className="media-grid"></span>
      <span className="media-number">01</span>
      <div className="media-art-copy">
        <small>{note.subject} · 学习札记</small>
        <strong>{note.tag}</strong>
      </div>
    </div>
  );
}

function DetailScreen({ note, showMedia, onBack }) {
  const [slide, setSlide] = useState(0);
  const media = Math.max(1, showMedia ? note.mediaCount : 1);
  return (
    <div className="detail-screen">
      <header className="detail-topbar">
        <button className="icon-button" onClick={onBack} aria-label="返回">
          <Icon name="back" size={23} />
        </button>
        <span>你今天又进步了一点点</span>
        <button className="icon-button" aria-label="收藏">
          <Icon name="bookmark" size={21} />
        </button>
      </header>
      <div className="detail-scroll">
        <div className="media-carousel">
          <MediaSlide index={slide} note={note} />
          {media > 1 && (
            <div className="media-dots">
              {Array.from({ length: Math.min(media, 3) }).map((_, index) => (
                <button
                  key={index}
                  className={slide === index ? "is-active" : ""}
                  onClick={() => setSlide(index)}
                  aria-label={`查看第 ${index + 1} 张媒体`}
                ></button>
              ))}
            </div>
          )}
        </div>
        <article className="detail-copy">
          <div className="detail-meta">
            <span>{note.subject}</span>
            <span>{note.date}</span>
          </div>
          <h1>{note.title}</h1>
          <p className="detail-lead">{note.summary}</p>
          <div className="detail-body">
            <p>真正有效的记录，不是把材料再抄一遍，而是留下“我当时为什么这样判断”的证据。</p>
            <p>下次再遇到类似题目时，先找到这条记录，再决定是否需要重复练习。能被快速调用的经验，才真正属于自己。</p>
          </div>
          <div className="detail-tags">
            <span>#{note.subject}</span>
            <span>#{note.tag}</span>
            <span>#今日复盘</span>
          </div>
        </article>
        <section className="recommend-section">
          <div className="list-heading">
            <div>
              <span className="section-kicker">CONTINUE</span>
              <h2>接着看</h2>
            </div>
          </div>
          {window.NOTE_MOCK.recommendations.map((item) => (
            <button className={`recommend-card tone-${item.tone}`} key={item.title}>
              <span>{item.meta}</span>
              <strong>{item.title}</strong>
              <Icon name="arrow" size={17} />
            </button>
          ))}
        </section>
      </div>
    </div>
  );
}

function UploadSheet({ onClose, onPublish }) {
  const [title, setTitle] = useState("");
  const [content, setContent] = useState("");
  const [subject, setSubject] = useState("行测");
  const [media, setMedia] = useState([]);
  const [error, setError] = useState("");
  const submit = (status) => {
    if (!title.trim()) {
      setError("先写下这次想记住的标题");
      return;
    }
    onPublish({ title: title.trim(), content: content.trim(), subject, status });
  };
  return (
    <div className="sheet-backdrop" onClick={onClose}>
      <section className="upload-sheet" onClick={(event) => event.stopPropagation()}>
        <div className="sheet-handle"></div>
        <div className="sheet-title">
          <div>
            <span className="section-kicker">NEW NOTE</span>
            <h2>记录今天的进步</h2>
          </div>
          <button className="icon-button" onClick={onClose}><Icon name="close" size={20} /></button>
        </div>
        <label className="field-label">标题</label>
        <input className="text-field" value={title} onChange={(event) => setTitle(event.target.value)} placeholder="例如：削弱题的三个判断入口" />
        <label className="field-label">科目</label>
        <div className="subject-switch">
          {["行测", "申论"].map((item) => (
            <button key={item} className={subject === item ? "is-active" : ""} onClick={() => setSubject(item)}>{item}</button>
          ))}
        </div>
        <label className="field-label">正文</label>
        <textarea className="text-area" value={content} onChange={(event) => setContent(event.target.value)} placeholder="写下判断过程、错因或下一步行动"></textarea>
        <div className="media-actions">
          <button onClick={() => setMedia([...media, { type: "image", name: `学习截图 ${media.length + 1}.png` }])}>
            <Icon name="image" size={18} />选择图片
          </button>
          <button onClick={() => setMedia([...media, { type: "video", name: `复盘片段 ${media.length + 1}.mp4` }])}>
            <Icon name="video" size={18} />选择视频
          </button>
        </div>
        {media.map((item, index) => (
          <div className="media-row" key={`${item.name}-${index}`}>
            <span><Icon name={item.type === "video" ? "video" : "image"} size={17} />{item.name}</span>
            <button onClick={() => setMedia(media.filter((_, i) => i !== index))} aria-label="移除媒体">
              <Icon name="trash" size={17} />
            </button>
          </div>
        ))}
        {error && <p className="form-error">{error}</p>}
        <div className="sheet-actions">
          <button className="secondary-action" onClick={() => submit("草稿")}>保存草稿</button>
          <button className="primary-action" onClick={() => submit("已发布")}>发布笔记</button>
        </div>
      </section>
    </div>
  );
}

function SettingRow({ title, detail, value, onClick }) {
  return (
    <button className="setting-row" onClick={onClick}>
      <span>{title}</span>
      <span className="setting-detail">
        {detail && <small>{detail}</small>}
        {typeof value === "boolean" ? (
          <i className={`mini-switch ${value ? "is-on" : ""}`}><b></b></i>
        ) : (
          <em>{value}</em>
        )}
      </span>
    </button>
  );
}

function MineScreen({ t, setTweak, onLogout }) {
  const [vibration, setVibration] = useState(true);
  const [fullscreen, setFullscreen] = useState(false);
  const [grey, setGrey] = useState(false);
  const themeName = t.theme === "paper" ? "纸页" : t.theme === "night" ? "深夜" : "海盐";
  return (
    <div className="mine-screen">
      <header className="mine-hero">
        <div className="avatar-mark">A</div>
        <h1>admin</h1>
        <p>记录不是任务，是给未来的自己留线索。</p>
      </header>
      <div className="mine-scroll">
        <section className="settings-group">
          <SettingRow title="切换主题" value={themeName} onClick={() => setTweak("theme", t.theme === "paper" ? "tide" : t.theme === "tide" ? "night" : "paper")} />
          <SettingRow title="语言切换" value="简体中文" onClick={() => window.__setToast("语言切换为原型演示")}/>
          <SettingRow title="震动反馈" value={vibration} onClick={() => setVibration(!vibration)} />
          <SettingRow title="强制全屏详情" detail="大屏下关闭双栏" value={fullscreen} onClick={() => setFullscreen(!fullscreen)} />
          <SettingRow title="灰度模式" value={grey} onClick={() => setGrey(!grey)} />
        </section>
        <section className="settings-group">
          <SettingRow title="检测更新" value="1.7.0" onClick={() => window.__setToast("已经是当前最新版本")}/>
          <SettingRow title="关于" value="进步笔记" onClick={() => window.__setToast("进步笔记 · 移动端交互原型")}/>
        </section>
        <button className="logout-button" onClick={onLogout}>退出登录</button>
      </div>
    </div>
  );
}

function ConfirmLogout({ onCancel, onConfirm }) {
  return (
    <div className="sheet-backdrop" onClick={onCancel}>
      <div className="confirm-card" onClick={(event) => event.stopPropagation()}>
        <span className="section-kicker">SIGN OUT</span>
        <h2>确认退出登录？</h2>
        <p>这是交互原型，不会影响真实账号。</p>
        <div className="sheet-actions">
          <button className="secondary-action" onClick={onCancel}>取消</button>
          <button className="primary-action danger-action" onClick={onConfirm}>确认退出</button>
        </div>
      </div>
    </div>
  );
}

function App() {
  const [tweaks, setTweak] = useTweaks(window.TWEAK_DEFAULTS);
  const theme = THEMES[tweaks.theme] || THEMES.paper;
  const [notes, setNotes] = useState(window.NOTE_MOCK.notes);
  const [tab, setTab] = useState("notes");
  const [detail, setDetail] = useState(null);
  const [subject, setSubject] = useState("全部科目");
  const [status, setStatus] = useState("全部状态");
  const [query, setQuery] = useState("");
  const [searchOpen, setSearchOpen] = useState(false);
  const [uploadOpen, setUploadOpen] = useState(false);
  const [logoutOpen, setLogoutOpen] = useState(false);
  const [toast, setToast] = useState("");

  const showToast = (message) => setToast(message);
  window.__setToast = showToast;
  useEffect(() => {
    if (!toast) return undefined;
    const timer = setTimeout(() => setToast(""), 2200);
    return () => clearTimeout(timer);
  }, [toast]);

  const appStyle = {
    "--chrome": theme.chrome,
    "--chrome-soft": theme.chromeSoft,
    "--ink": theme.ink,
    "--ink-soft": theme.inkSoft,
    "--paper": theme.paper,
    "--surface": theme.surface,
    "--muted": theme.muted,
    "--line": theme.line,
    "--accent": theme.accent,
    "--accent-soft": theme.accentSoft,
    "--sage": theme.sage,
    "--sage-soft": theme.sageSoft,
    "--rail": theme.rail,
    "--glow": theme.glow,
  };

  const publishNote = ({ title, content, subject: nextSubject, status: nextStatus }) => {
    const note = {
      id: `N-${String(Date.now()).slice(-6)}`,
      title,
      subject: nextSubject,
      status: nextStatus,
      summary: content || "这次的记录还没有正文，先把标题留下，稍后继续补充。",
      date: "刚刚",
      mediaCount: 0,
      mediaType: "长文",
      duration: "1 分钟",
      tone: "sage",
      tag: nextSubject === "申论" ? "申论表达" : "今日练习",
    };
    setNotes([note, ...notes]);
    setUploadOpen(false);
    setTab("notes");
    setDetail(null);
    setSubject("全部科目");
    setStatus("全部状态");
    showToast(nextStatus === "草稿" ? "草稿已保存" : "笔记已发布");
  };

  const content = detail ? (
    <DetailScreen note={detail} showMedia={tweaks.showMedia} onBack={() => setDetail(null)} />
  ) : tab === "notes" ? (
    <NotesScreen
      notes={notes}
      query={query}
      searchOpen={searchOpen}
      subject={subject}
      status={status}
      radius={tweaks.radius}
      showMedia={tweaks.showMedia}
      onQuery={setQuery}
      onSearchToggle={() => {
        setSearchOpen(!searchOpen);
        if (searchOpen) setQuery("");
      }}
      onSubject={setSubject}
      onStatus={setStatus}
      onOpen={setDetail}
      onUpload={() => setUploadOpen(true)}
    />
  ) : (
    <MineScreen t={tweaks} setTweak={setTweak} onLogout={() => setLogoutOpen(true)} />
  );

  return (
    <>
      <main className="prototype-stage">
        <div className="prototype-note">
          <span>IPHONE 16</span>
          <strong>393 × 852</strong>
        </div>
        <div className="device-scale">
          <IOSDevice width={393} height={852} dark>
            <div className={`app-shell density-${tweaks.density}`} style={appStyle}>
              <div className="app-content">{content}</div>
              {!detail && <BottomNav active={tab} onChange={(next) => { setTab(next); setSearchOpen(false); }} />}
              {uploadOpen && <UploadSheet onClose={() => setUploadOpen(false)} onPublish={publishNote} />}
              {logoutOpen && (
                <ConfirmLogout
                  onCancel={() => setLogoutOpen(false)}
                  onConfirm={() => { setLogoutOpen(false); showToast("已退出登录（原型模拟）"); }}
                />
              )}
              {toast && <div className="toast">{toast}</div>}
            </div>
          </IOSDevice>
        </div>
      </main>

      <button
        className="tweaks-launch"
        onClick={() => window.postMessage({ type: "miaoda:tweaks:activate" }, "*")}
      >
        <Icon name="sliders" size={17} />
        风格
      </button>

      <TweaksPanel title="风格">
        <TweakSection label="视觉方向" />
        <TweakRadio
          label="主题"
          value={tweaks.theme}
          options={[
            { value: "paper", label: "纸页" },
            { value: "tide", label: "海盐" },
            { value: "night", label: "深夜" },
          ]}
          onChange={(value) => setTweak("theme", value)}
        />
        <TweakSection label="布局" />
        <TweakRadio
          label="信息密度"
          value={tweaks.density}
          options={[
            { value: "compact", label: "紧凑" },
            { value: "comfortable", label: "舒展" },
          ]}
          onChange={(value) => setTweak("density", value)}
        />
        <TweakSlider
          label="卡片圆角"
          value={tweaks.radius}
          min={8}
          max={26}
          unit="px"
          onChange={(value) => setTweak("radius", value)}
        />
        <TweakToggle
          label="显示媒体信息"
          value={tweaks.showMedia}
          onChange={(value) => setTweak("showMedia", value)}
        />
      </TweaksPanel>
    </>
  );
}

ReactDOM.createRoot(document.getElementById("root")).render(<App />);
