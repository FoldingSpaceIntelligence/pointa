const translations = {
  zh: {
    skipLink: "跳到主要内容",
    navHow: "怎么用",
    navBoundary: "边界",
    navOpenSource: "开源",
    navRoadmap: "路线图",
    langButton: "EN",
    langAria: "Switch to English",
    github: "GitHub",
    heroEyebrow: "开源 · Android · 可自托管",
    heroTitleA: "指点一下，",
    heroTitleB: "比说十遍更清楚。",
    heroLede: "远程教家人用手机时，看见她的屏幕，直接指在那一格上。只指，不控制；痕迹 3 秒后消失。",
    viewGithub: "查看 GitHub",
    seeRoadmap: "看下一步做什么",
    proofNoControl: "不远程控制",
    proofNoRecording: "不录像",
    proofNoAccount: "不需要账号",
    carouselLabel: "指点一下真实 App 截图轮播",
    carouselViewport: "真实 App 截图轮播，可左右滑动",
    carouselPrev: "上一张截图",
    carouselNext: "下一张截图",
    carouselGo1: "查看第 1 张截图：首页",
    carouselGo2: "查看第 2 张截图：共享屏幕",
    carouselGo3: "查看第 3 张截图：房间号",
    carouselGo4: "查看第 4 张截图：她的手机正在被指点",
    carouselGo5: "查看第 5 张截图：输入房间号",
    carouselGo6: "查看第 6 张截图：家人的指点画面",
    shotHomeCaption: "首页 · 两个入口",
    shotStartCaption: "我不会 · 共享屏幕",
    shotRoomCaption: "我不会 · 房间号",
    shotLearnerGuideCaption: "我不会 · 正在指导",
    shotHelperRoomCaption: "我来教 · 输入房间号",
    shotHelperGuideCaption: "我来教 · 正在指导",
    shotHomeAlt: "指点一下首页，提供“我不会”和“我来教”两个入口",
    shotStartAlt: "她选择“我不会”后，Android 请求共享整个屏幕",
    shotRoomAlt: "她拿到一个六位房间号，等待家人连接",
    shotLearnerGuideAlt: "家人连接后，在她的屏幕上圈出下一步",
    shotHelperRoomAlt: "家人输入六位房间号，准备连接",
    shotHelperGuideAlt: "家人看到她的屏幕，并通过红点和圈直接指点",
    howKicker: "一次完整的帮助",
    howTitle: "从“我不会”到“我会了”，只多一个步骤。",
    step1Title: "她说：我不会",
    step1Body: "打开指点一下，点绿色按钮，得到一个 6 位数字。她随后切回真正要操作的 App。",
    step2Title: "你输入数字",
    step2Body: "输入 6 位数字后自动连接。你看到她的屏幕，也能听见她说话。",
    step3Title: "你直接指",
    step3Body: "拖动是一笔，轻点是一个脉冲圈。不用解释“上面那个、右边一点”，指给她看即可。",
    originKicker: "它从哪里来",
    originQuote: "“是点上面那个，还是下面那个？”",
    originBody: "指点一下不是从“远程控制”开始的，而是从一次怎么都教不会的电话开始的。电话里，我看不到妈妈的屏幕；她也不知道我刚才说的到底对应哪一个按钮。操作很小，着急却是真的。",
    originBody2: "所以第一版只做一件事：让她把屏幕给家人看，家人在上面直接指。没有账号，没有设备列表，也没有“接管手机”。",
    originSignature: "一个为家人做的小工具 · 仍然很小，但足够有用",
    boundaryKicker: "产品的边界",
    boundaryTitle: "她随时知道你在看，也知道怎么结束。",
    boundaryIntro: "信任不是一句“我们很安全”。它应该体现在少做一步、少拿一个权限、少留一份数据。",
    boundary1Title: "痕迹只留 3 秒",
    boundary1Body: "圈、线和点击脉冲在 3 秒后淡出。没有历史记录，也没有截图入口。",
    boundary2Title: "远程控制能力",
    boundary2Body: "不申请无障碍服务，不模拟点击，不替她输入。她始终自己完成操作。",
    boundary3Title: "个明确用途",
    boundary3Body: "共享只在这次帮助中出现。她把系统录屏授权结束，连接也就结束。",
    boundaryNote: "信令服务只做 6 位数字配对和 SDP/ICE 转发，不承载屏幕内容。媒体由 WebRTC 加密传输；使用 TURN 时也只是中继加密包。",
    ossKicker: "开源，不是宣传词",
    ossTitle: "小到可以读完，能自己部署。",
    ossIntro: "你可以检查信令服务、自己运行 coturn、构建没有默认服务器的 APK，也可以只贡献一台旧手机的测试结果。",
    arch1Title: "Android 客户端",
    arch1Body: "Kotlin + MediaProjection + WebRTC。屏幕和批注只在这次远程帮助中流通。",
    arch2Title: "6 位数字信令",
    arch2Body: "一个 Node.js 服务，随机、单次、10 分钟过期。没有账号和数据库。",
    arch3Title: "可选的 TURN",
    arch3Body: "跨 Wi-Fi 和蜂窝网络时使用。官方部署与自托管共用公开协议。",
    codeLicense: "MIT License",
    codeRepo: "浏览仓库",
    platformKicker: "平台现状",
    platformTitle: "Android 先跑通，iOS 认真另做。",
    available: "可用",
    androidTitle: "已经能完成一次真实帮助",
    androidBody: "真机端到端验证通过。公开构建需要自建信令服务；私有服务地址不会进入仓库或公开 APK。",
    androidPoint1: "整屏共享、双向语音、跨 App 指点",
    androidPoint2: "不同屏幕比例下保持指点位置一致",
    androidPoint3: "支持 WSS 与自建 TURN",
    downloadRelease: "查看公开构建",
    researching: "研究中",
    iosTitle: "不是把 Android 直接搬过去",
    iosBody: "iOS 不支持同样的跨 App 悬浮批注。海外版要先验证 ReplayKit、语音与新的指点方式，再决定是否付费发布。",
    iosPoint1: "ReplayKit Broadcast Upload Extension 验证",
    iosPoint2: "语音优先、指点次之的交互设计",
    iosPoint3: "StoreKit 2 买断或订阅方案评估",
    readIosPlan: "阅读 iOS 技术路线",
    roadmapKicker: "接下来",
    roadmapTitle: "先把“能用”做扎实，再做“更多人能用”。",
    fullRoadmap: "完整路线图",
    roadmap1Title: "发布质量",
    roadmap1Body: "真实设备兼容性、首次使用引导、公开自托管 APK 和更清楚的发布说明。",
    statusNow: "现在",
    roadmap2Title: "中英双语与无障碍",
    roadmap2Body: "系统语言跟随、字号缩放、对比度、屏幕阅读器标签和明确的连接状态。",
    statusNext: "下一步",
    roadmap3Title: "可信的公开版本",
    roadmap3Body: "可复现构建、正式签名、校验和、TURN 凭据轮换和更完整的自托管验证。",
    statusPlanned: "计划中",
    roadmap4Title: "海外实验版本",
    roadmap4Body: "先做 ReplayKit 技术验证，再设计适合 iOS 的语音与指点闭环。",
    statusResearch: "研究",
    communityKicker: "一起把它做好",
    communityTitle: "一台旧手机、一句更清楚的文案，都是贡献。",
    communityBody: "项目还需要不同品牌的 Android 兼容性反馈、无障碍建议、中英文校对和自托管测试。所有代码使用 MIT License。",
    starProject: "给项目一个 Star",
    contribute: "参与贡献",
    footerLine: "为第一次教家人用手机的那通电话而做。",
    footerChineseReadme: "中文 README",
    footerEnglishReadme: "English README",
    footerSecurity: "安全",
    footerLicense: "MIT License",
    navDemo: "演示",
    navDownload: "下载",
    heroPrimary: "看它怎么工作",
    heroDownload: "或者，直接下载 Android 版",
    demoKicker: "在线交互原型",
    demoTitle: "不用录屏，\n直接试一遍。",
    demoLede: "两台手机已经放进网页。点击「我不会」，再在另一台输入房间号，就能体验一次完整的远程指点。",
    demoBeat1Title: "她说：我不会",
    demoBeat1Body: "点绿色按钮，得到 6 位数字，然后回到真正要操作的 App。",
    demoBeat2Title: "你输入数字",
    demoBeat2Body: "6 位输满自动连上。你看见她的屏幕，也能听见她说话。",
    demoBeat3Title: "你直接指",
    demoBeat3Body: "拖动画一笔，轻点是一个脉冲圈。不用解释「上面那个、右边一点」。",
    demoMarkLabel: "指在这里",
    demoCaption: "她的屏幕 · 你的笔迹",
    demoNote: "这是网页原型，屏幕画面、语音与网络为模拟；所有痕迹 3 秒后消失。",
    prototypeOpen: "全屏打开",
    prototypeBadge: "可交互",
    prototypeFrameHint: "两台手机 · 一次完整的帮助",
    prototypeMobileTitle: "交互原型",
    prototypeMobileBody: "建议在桌面打开双机联动；手机上可直接进入全屏原型。",
    prototypeMobileOpen: "打开交互原型",
    downloadKicker: "下载",
    downloadTitle: "装上，试一次真正的帮助。",
    downloadIntro: "公开版不内置服务器，需要你自建；官方托管目前只给家人和少量朋友。",
    downloadPublicTag: "公开自建版",
    downloadPublicTitle: "下载 APK，连上你自己的服务",
    downloadPublicBody: "和官方版是同一套代码。信令服务和 TURN 需要自己部署，地址不写进 APK。",
    downloadPoint1: "整屏共享 · 双向语音 · 跨 App 指点",
    downloadPoint2: "6 位数字，单次有效，10 分钟过期",
    downloadPoint3: "WebRTC 加密；不需要账号，不录像",
    downloadPublicCta: "下载 APK",
    downloadGuideCta: "自建指南",
    downloadBuildTag: "自己构建",
    downloadBuildTitle: "从源码到一台能用的服务器",
    downloadBuildBody: "Android 用 Gradle 构建；服务端是 Node + Docker Compose，一台广州服务器就能跑。",
    downloadBuildPoint1: "android/：Kotlin + WebRTC 客户端",
    downloadBuildPoint2: "server/：6 位数字配对与 SDP/ICE 转发",
    downloadBuildPoint3: "infra/：Docker Compose + coturn",
    downloadBuildCta: "构建说明",
    downloadComposeCta: "Compose 文件",
    downloadOfficialTag: "官方托管",
    downloadOfficialBody: "只给家人和少量朋友，邀请制，不开放公开注册。想自己用，请自建或从源码构建。",
    downloadNote: "公开仓库和公开 APK 都不包含官方域名或 TURN 凭据。官方托管是邀请制，不开放公开注册。",
    starAria: "在 GitHub 上给项目一个 Star",
    shareOnX: "分享到 X",
    pressKit: "媒体资料",
    brandGuide: "品牌规范"
  },
  en: {
    skipLink: "Skip to main content",
    navHow: "How it works",
    navBoundary: "Boundary",
    navOpenSource: "Open source",
    navRoadmap: "Roadmap",
    langButton: "中文",
    langAria: "切换到中文",
    github: "GitHub",
    heroEyebrow: "Open source · Android · Self-hostable",
    heroTitleA: "Point once.",
    heroTitleB: "Skip the tenth explanation.",
    heroLede: "See your family member's screen while helping remotely, then point directly at the right place. Pointing only, no control; every mark disappears after three seconds.",
    viewGithub: "View on GitHub",
    seeRoadmap: "See what comes next",
    proofNoControl: "No remote control",
    proofNoRecording: "No recording",
    proofNoAccount: "No account",
    carouselLabel: "Real pointa app screenshot carousel",
    carouselViewport: "Real app screenshots. Swipe left or right to browse.",
    carouselPrev: "Previous screenshot",
    carouselNext: "Next screenshot",
    carouselGo1: "Show screenshot 1: Home",
    carouselGo2: "Show screenshot 2: Screen sharing",
    carouselGo3: "Show screenshot 3: Room code",
    carouselGo4: "Show screenshot 4: Her screen being guided",
    carouselGo5: "Show screenshot 5: Entering the room code",
    carouselGo6: "Show screenshot 6: The helper pointing",
    shotHomeCaption: "Home · two choices",
    shotStartCaption: "I need help · share screen",
    shotRoomCaption: "I need help · room code",
    shotLearnerGuideCaption: "I need help · being guided",
    shotHelperRoomCaption: "I can help · enter code",
    shotHelperGuideCaption: "I can help · guiding",
    shotHomeAlt: "pointa home screen with I need help and I can help choices",
    shotStartAlt: "Android asks to share the entire screen after she taps I need help",
    shotRoomAlt: "A six-digit room code is shown while waiting for a family member",
    shotLearnerGuideAlt: "A family member circles the next step on her screen",
    shotHelperRoomAlt: "The helper enters the six-digit room code",
    shotHelperGuideAlt: "The helper sees her screen and points with a red dot and circle",
    howKicker: "One complete help session",
    howTitle: "From “I don't know” to “I've got it” with one extra step.",
    step1Title: "She says: I need help",
    step1Body: "Open pointa, tap the green button, and receive a six-digit code. Then return to the app she actually needs.",
    step2Title: "You enter the code",
    step2Body: "The app connects automatically after six digits. You can see her screen and hear her voice.",
    step3Title: "You point directly",
    step3Body: "Drag to draw a line or tap for a pulse. No more “the one above, a little to the right.” Just show her.",
    originKicker: "Where it began",
    originQuote: "“Is it the top one or the bottom one?”",
    originBody: "pointa did not begin with remote control. It began with a call that would not land. I could not see my mother's screen, and she could not tell which button I meant. The task was small; the frustration was real.",
    originBody2: "The first version does one thing: let her show the screen to someone she trusts, and let that person point. No account, no device list, no taking over the phone.",
    originSignature: "A small tool made for family · still small, but useful",
    boundaryKicker: "Product boundary",
    boundaryTitle: "She always knows you are looking, and how to stop.",
    boundaryIntro: "Trust is not a slogan. It should mean fewer steps, fewer permissions, and less data retained.",
    boundary1Title: "Marks last 3 seconds",
    boundary1Body: "Circles, lines, and tap pulses fade after three seconds. There is no history and no screenshot control.",
    boundary2Title: "Remote-control capability",
    boundary2Body: "No accessibility service, no simulated taps, no entering text for her. She completes the action herself.",
    boundary3Title: "Explicit purpose",
    boundary3Body: "Sharing exists only for this help session. When she ends the system screen-sharing permission, the session ends.",
    boundaryNote: "The signaling service only pairs six-digit codes and forwards SDP/ICE; it does not carry screen content. WebRTC encrypts media, and TURN only relays encrypted packets when direct connectivity fails.",
    ossKicker: "Open source in practice",
    ossTitle: "Small enough to inspect. Yours to self-host.",
    ossIntro: "Inspect the signaling service, run coturn, build an APK with no default server, or contribute a device test from an older phone.",
    arch1Title: "Android client",
    arch1Body: "Kotlin, MediaProjection, and WebRTC. Screen and annotation data exist only for the active help session.",
    arch2Title: "Six-digit signaling",
    arch2Body: "A Node.js service with random, single-use codes that expire after ten minutes. No accounts or database.",
    arch3Title: "Optional TURN",
    arch3Body: "Used across Wi-Fi and cellular networks. Official and self-hosted deployments share the public protocol.",
    codeLicense: "MIT License",
    codeRepo: "Browse repository",
    platformKicker: "Platform status",
    platformTitle: "Android is working. iOS deserves its own design.",
    available: "Available",
    androidTitle: "A complete help session already works",
    androidBody: "Validated end to end on physical devices. The public build requires a self-hosted signaling service; private addresses never enter the repository or public APK.",
    androidPoint1: "Full-screen sharing, two-way voice, cross-app pointing",
    androidPoint2: "Accurate positioning across different screen ratios",
    androidPoint3: "WSS and self-hosted TURN support",
    downloadRelease: "View public builds",
    researching: "Research",
    iosTitle: "Not a direct port of Android",
    iosBody: "iOS does not allow the same cross-app floating annotation layer. The overseas edition needs ReplayKit, voice, and a new pointing model before a paid release is credible.",
    iosPoint1: "ReplayKit Broadcast Upload Extension spike",
    iosPoint2: "Voice-first, point-second interaction design",
    iosPoint3: "StoreKit 2 purchase or subscription evaluation",
    readIosPlan: "Read the iOS technical path",
    roadmapKicker: "What comes next",
    roadmapTitle: "Make the useful path solid, then make it useful to more people.",
    fullRoadmap: "Full roadmap",
    roadmap1Title: "Release quality",
    roadmap1Body: "Physical-device compatibility, first-run guidance, a public self-hosted APK, and clearer release notes.",
    statusNow: "Now",
    roadmap2Title: "Bilingual and accessible",
    roadmap2Body: "System-language support, font scaling, contrast, screen-reader labels, and explicit connection states.",
    statusNext: "Next",
    roadmap3Title: "A trustworthy public release",
    roadmap3Body: "Reproducible builds, production signing, checksums, TURN credential rotation, and stronger self-host verification.",
    statusPlanned: "Planned",
    roadmap4Title: "Overseas iOS experiment",
    roadmap4Body: "Validate ReplayKit first, then design a voice and pointing loop that fits iOS.",
    statusResearch: "Research",
    communityKicker: "Help shape it",
    communityTitle: "An old phone or a clearer sentence can both be contributions.",
    communityBody: "The project needs Android compatibility reports across vendors, accessibility feedback, Chinese and English copy review, and self-hosting tests. The code is MIT licensed.",
    starProject: "Star the project",
    contribute: "Contribute",
    footerLine: "Made for the first phone-help call in every family.",
    footerChineseReadme: "Chinese README",
    footerEnglishReadme: "English README",
    footerSecurity: "Security",
    footerLicense: "MIT License",
    navDemo: "Demo",
    navDownload: "Download",
    heroPrimary: "See how it works",
    heroDownload: "Or download the Android build",
    demoKicker: "Interactive prototype",
    demoTitle: "Skip the screen recording.\nTry the flow.",
    demoLede: "Both phones are embedded in this page. Tap “I need help”, enter the room code on the other phone, and walk through a complete remote help session.",
    demoBeat1Title: "She says: I need help",
    demoBeat1Body: "Tap the green button, get a six-digit code, then return to the app she actually needs.",
    demoBeat2Title: "You enter the code",
    demoBeat2Body: "It connects automatically after six digits. You see her screen and hear her voice.",
    demoBeat3Title: "You point directly",
    demoBeat3Body: "Drag to draw, tap for a pulse. No more “the one above, a little to the right.”",
    demoMarkLabel: "Point here",
    demoCaption: "Her screen · your marks",
    demoNote: "This is a web prototype: screen content, audio, and network are simulated. Every mark lasts three seconds.",
    prototypeOpen: "Open full screen",
    prototypeBadge: "Interactive",
    prototypeFrameHint: "Two phones · one complete help session",
    prototypeMobileTitle: "Interactive prototype",
    prototypeMobileBody: "Use a desktop for the side-by-side demo, or open the full-screen prototype on this phone.",
    prototypeMobileOpen: "Open prototype",
    downloadKicker: "Download",
    downloadTitle: "Install it and try a real help session.",
    downloadIntro: "The public build has no default server, so you host your own. Official hosting is invite-only for family and a few friends.",
    downloadPublicTag: "Public self-hosted build",
    downloadPublicTitle: "Download the APK, point it at your server",
    downloadPublicBody: "Same codebase as the official build. You deploy signaling and TURN; no address is baked into the APK.",
    downloadPoint1: "Full-screen sharing · two-way voice · cross-app pointing",
    downloadPoint2: "Six-digit codes, single use, ten-minute expiry",
    downloadPoint3: "Encrypted WebRTC; no account, no recording",
    downloadPublicCta: "Download APK",
    downloadGuideCta: "Self-host guide",
    downloadBuildTag: "Build it yourself",
    downloadBuildTitle: "From source to a working server",
    downloadBuildBody: "Build Android with Gradle; run the Node signaling service and coturn with Docker Compose on one server.",
    downloadBuildPoint1: "android/: Kotlin + WebRTC client",
    downloadBuildPoint2: "server/: six-digit pairing and SDP/ICE relay",
    downloadBuildPoint3: "infra/: Docker Compose + coturn",
    downloadBuildCta: "Build instructions",
    downloadComposeCta: "Compose file",
    downloadOfficialTag: "Official hosting",
    downloadOfficialBody: "Invite-only for family and a few friends; no public sign-up. To use it yourself, self-host or build from source.",
    downloadNote: "The public repository and public APKs contain no official domain or TURN credentials. Official hosting is invite-only.",
    starAria: "Star the project on GitHub",
    shareOnX: "Share on X",
    pressKit: "Press kit",
    brandGuide: "Brand"
  }
};

const fallbackLanguage = "zh";
const storedLanguage = localStorage.getItem("pointat-language");
const queryLanguage = new URLSearchParams(window.location.search).get("lang");
const initialLanguage = queryLanguage === "en" || storedLanguage === "en" ? "en" : fallbackLanguage;

function setupScreenshotCarousel() {
  const root = document.querySelector("[data-screenshot-carousel]");
  if (!root) return;

  const viewport = root.querySelector("[data-carousel-viewport]");
  const track = root.querySelector("[data-carousel-track]");
  const slides = Array.from(root.querySelectorAll("[data-carousel-slide]"));
  const dots = Array.from(root.querySelectorAll("[data-carousel-dot]"));
  const previous = root.querySelector("[data-carousel-prev]");
  const next = root.querySelector("[data-carousel-next]");
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
  let current = 0;
  let timer = null;
  let pointerStart = null;

  if (!viewport || !track || slides.length < 2) return;

  function paint(index) {
    current = (index + slides.length) % slides.length;
    track.style.transform = `translate3d(-${current * 100}%, 0, 0)`;
    slides.forEach((slide, slideIndex) => {
      const active = slideIndex === current;
      slide.classList.toggle("is-active", active);
      slide.setAttribute("aria-hidden", String(!active));
    });
    dots.forEach((dot, dotIndex) => {
      const active = dotIndex === current;
      dot.classList.toggle("is-active", active);
      if (active) dot.setAttribute("aria-current", "true");
      else dot.removeAttribute("aria-current");
    });
  }

  function stop() {
    window.clearInterval(timer);
    timer = null;
  }

  function start() {
    stop();
    if (reducedMotion.matches || document.hidden) return;
    timer = window.setInterval(() => paint(current + 1), 5200);
  }

  function move(index) {
    paint(index);
    start();
  }

  previous?.addEventListener("click", () => move(current - 1));
  next?.addEventListener("click", () => move(current + 1));
  dots.forEach((dot, index) => dot.addEventListener("click", () => move(index)));

  root.addEventListener("pointerenter", stop);
  root.addEventListener("pointerleave", start);
  root.addEventListener("focusin", stop);
  root.addEventListener("focusout", (event) => {
    if (!root.contains(event.relatedTarget)) start();
  });

  viewport.addEventListener("pointerdown", (event) => {
    if (event.target.closest("button") || event.button !== 0) return;
    pointerStart = { x: event.clientX, y: event.clientY };
    viewport.setPointerCapture?.(event.pointerId);
    stop();
  });

  viewport.addEventListener("pointerup", (event) => {
    if (!pointerStart) return;
    const x = event.clientX - pointerStart.x;
    const y = event.clientY - pointerStart.y;
    pointerStart = null;
    if (Math.abs(x) > 38 && Math.abs(x) > Math.abs(y)) move(current + (x < 0 ? 1 : -1));
    else start();
  });

  viewport.addEventListener("pointercancel", () => {
    pointerStart = null;
    start();
  });

  viewport.addEventListener("keydown", (event) => {
    if (event.key === "ArrowLeft") {
      event.preventDefault();
      move(current - 1);
    }
    if (event.key === "ArrowRight") {
      event.preventDefault();
      move(current + 1);
    }
  });

  document.addEventListener("visibilitychange", () => {
    if (document.hidden) stop();
    else start();
  });
  if (reducedMotion.addEventListener) reducedMotion.addEventListener("change", start);
  else reducedMotion.addListener?.(start);

  paint(0);
  start();
}

function applyLanguage(language) {
  const dictionary = translations[language] ?? translations[fallbackLanguage];
  document.documentElement.lang = language === "zh" ? "zh-CN" : "en";
  document.documentElement.dataset.language = language;

  document.querySelectorAll("[data-i18n]").forEach((element) => {
    const value = dictionary[element.dataset.i18n];
    if (value) {
      element.textContent = value;
    }
  });

  document.querySelectorAll("[data-i18n-alt]").forEach((element) => {
    const value = dictionary[element.dataset.i18nAlt];
    if (value) element.setAttribute("alt", value);
  });

  const heroBrand = document.querySelector('[data-i18n="heroTitleA"]');
  if (heroBrand && language === "zh") {
    heroBrand.innerHTML = '指<span class="brand-point">点</span>一下，';
  }

  document.querySelectorAll("[data-i18n-aria-label]").forEach((element) => {
    const value = dictionary[element.dataset.i18nAriaLabel];
    if (value) {
      element.setAttribute("aria-label", value);
    }
  });

  const toggle = document.querySelector("[data-language-toggle]");
  if (toggle) {
    toggle.setAttribute("aria-pressed", language === "en" ? "true" : "false");
  }

  document.title = language === "zh"
    ? "指点一下 · pointa"
    : "pointa · Point once, help clearly";

  const description = language === "zh"
    ? "指点一下 pointa 是一个开源 Android 远程指点工具：看见家人的屏幕，直接指给她看。只指，不控制；不录像；3 秒后消失。"
    : "pointa is an open-source Android tool for helping family remotely: see their screen and point directly at the next step. No control, no recording, three-second marks.";
  document.querySelector('meta[name="description"]')?.setAttribute("content", description);
}

function setLanguage(language) {
  const nextLanguage = language === "en" ? "en" : "zh";
  localStorage.setItem("pointat-language", nextLanguage);
  applyLanguage(nextLanguage);
}

document.querySelector("[data-language-toggle]")?.addEventListener("click", () => {
  const current = document.documentElement.dataset.language === "en" ? "en" : "zh";
  setLanguage(current === "en" ? "zh" : "en");
});

setupScreenshotCarousel();
applyLanguage(initialLanguage);

(async function loadGitHubStars() {
  const badge = document.querySelector("[data-github-stars]");
  const value = badge?.querySelector("[data-star-count]");
  if (!badge || !value) return;
  const cacheKey = "pointat-star-count";
  const paint = (count) => {
    if (typeof count !== "number" || count < 1) return;
    value.textContent = count >= 1000 ? `${(count / 1000).toFixed(1).replace(/\.0$/, "")}k` : String(count);
    badge.hidden = false;
  };
  const cached = sessionStorage.getItem(cacheKey);
  if (cached && !Number.isNaN(Number(cached))) paint(Number(cached));
  try {
    const response = await fetch("https://api.github.com/repos/FoldingSpaceIntelligence/pointa", {
      headers: { Accept: "application/vnd.github+json" }
    });
    if (!response.ok) return;
    const data = await response.json();
    if (typeof data.stargazers_count === "number") {
      sessionStorage.setItem(cacheKey, String(data.stargazers_count));
      paint(data.stargazers_count);
    }
  } catch (_) {
    /* progressive enhancement only */
  }
})();
