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
    carouselGo2: "查看第 2 张截图：输入房间号",
    carouselGo3: "查看第 3 张截图：共享屏幕确认",
    carouselGo4: "查看第 4 张截图：悬浮窗权限引导",
    carouselGo5: "查看第 5 张截图：麦克风权限请求",
    carouselGo6: "查看第 6 张截图：帮助页",
    shotHomeCaption: "首页 · 两个入口",
    shotStartCaption: "我来教 · 输入房间号",
    shotRoomCaption: "我不会 · 共享屏幕确认",
    shotLearnerGuideCaption: "我不会 · 开启悬浮窗",
    shotHelperRoomCaption: "我不会 · 麦克风授权",
    shotHelperGuideCaption: "帮助 · 隐私与使用说明",
    shotHomeAlt: "指点一下首页，提供“我不会”和“我来教”两个入口",
    shotStartAlt: "家人输入六位房间号的数字键盘，已键入 1-2-3（未连接）",
    shotRoomAlt: "她点「我不会」后，Android 弹出共享整个屏幕的系统确认",
    shotLearnerGuideAlt: "「我不会」后的悬浮窗权限引导，第一步（共 4 步）",
    shotHelperRoomAlt: "Android 弹出麦克风权限请求：要允许指点一下录音吗？",
    shotHelperGuideAlt: "v1.0.4 帮助页的四步纯文字说明、隐私边界与 APP 备案号",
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
    androidBody: "真机端到端验证通过。官方公开构建已内置信令服务，首次使用无需自建；高级用户仍可切换自建。",
    androidPoint1: "整屏共享、双向语音、跨 App 指点",
    androidPoint2: "不同屏幕比例下保持指点位置一致",
    androidPoint3: "支持 WSS 与自建 TURN",
    downloadRelease: "查看公开构建",
    researching: "验证中",
    iosTitle: "原生原型，仍在验证",
    iosBody: "iOS 使用原生 Swift 原型：ReplayKit 录屏、语音与指点镜已实现并在真机验证。仍有开放缺陷，尚未上架。",
    iosPoint1: "ReplayKit 录屏、语音与指点镜原型",
    iosPoint2: "iPhone 真机验证中，开放缺陷修复中",
    iosPoint3: "国内免费版与海外付费版尚未上架",
    readIosPlan: "阅读 iOS 技术路线",
    roadmapKicker: "接下来",
    roadmapTitle: "先把“能用”做扎实，再做“更多人能用”。",
    fullRoadmap: "完整路线图",
    roadmap1Title: "上架与稳定",
    roadmap1Body: "iOS 真机质量门禁、Google Play 生产审核、国内 APP 备案与首批商店上架。",
    statusNow: "现在",
    roadmap2Title: "原生原型验证",
    roadmap2Body: "ReplayKit 录屏、语音与指点镜已有原生原型；开放缺陷、真机验证与 App Store 审核仍待完成。",
    statusNext: "下一步",
    roadmap3Title: "国内与海外双版本",
    roadmap3Body: "国内免费版与 Google Play 海外付费版：APP 备案、隐私披露、签名与商店材料。",
    statusPlanned: "计划中",
    roadmap4Title: "可行性与 AppGallery",
    roadmap4Body: "录屏、WebRTC 与指点镜真机验证通过前，不宣称可用或上架时间。",
    statusResearch: "验证中",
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
    downloadIntro: "官方 Android 版已内置信令服务，安装即可使用；高级用户仍可切换到自建服务器。",
    downloadPublicTag: "官方 Android 版",
    downloadPublicTitle: "下载 APK，开箱可用",
    downloadPublicBody: "官方信令服务已内置，不必自备服务器。高级用户仍可选择自建。",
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
    downloadOfficialTag: "官方 Android 版",
    downloadOfficialBody: "官方 Android 发布包已内置信令服务，安装即可使用。高级用户仍可切换到自建服务器。",
    downloadNote: "公开仓库不包含官方信令地址或 TURN 凭据。官方 Android 发布包已内置服务，高级用户仍可自建。",
    starAria: "在 GitHub 上给项目一个 Star",
    shareOnX: "分享到 X",
    pressKit: "媒体资料",
    brandGuide: "品牌规范",
    footerPrivacy: "隐私政策"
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
    carouselGo2: "Show screenshot 2: Entering the room code",
    carouselGo3: "Show screenshot 3: Screen-share consent",
    carouselGo4: "Show screenshot 4: Overlay-permission guide",
    carouselGo5: "Show screenshot 5: Microphone permission request",
    carouselGo6: "Show screenshot 6: Help page",
    shotHomeCaption: "Home · two choices",
    shotStartCaption: "I can help · enter code",
    shotRoomCaption: "I need help · screen-share consent",
    shotLearnerGuideCaption: "I need help · overlay permission",
    shotHelperRoomCaption: "I need help · microphone permission",
    shotHelperGuideCaption: "Help · privacy and how-to",
    shotHomeAlt: "pointa home screen with I need help and I can help choices",
    shotStartAlt: "Numeric keypad for entering a six-digit room code; 1-2-3 typed, not yet connected",
    shotRoomAlt: "After she taps I need help, Android shows the system prompt to share the entire screen",
    shotLearnerGuideAlt: "Overlay-permission guide after tapping I need help, step 1 of 4",
    shotHelperRoomAlt: "Android microphone permission prompt: allow pointa to record audio?",
    shotHelperGuideAlt: "v1.0.4 help page with four text-only steps, privacy boundaries and the Chinese APP filing number",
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
    androidBody: "Validated end to end on physical devices. The official public build includes the signaling service, so no setup is required; advanced users can still switch to self-hosting.",
    androidPoint1: "Full-screen sharing, two-way voice, cross-app pointing",
    androidPoint2: "Accurate positioning across different screen ratios",
    androidPoint3: "WSS and self-hosted TURN support",
    downloadRelease: "View public builds",
    researching: "In validation",
    iosTitle: "Native prototype, still in validation",
    iosBody: "iOS uses a native Swift prototype with ReplayKit capture, voice, and a pointer lens. It is in device validation, has open defects, and is not on the App Store yet.",
    iosPoint1: "ReplayKit capture, voice, and pointer lens prototype",
    iosPoint2: "Physical-device validation and open-defect fixes in progress",
    iosPoint3: "China free and overseas paid editions not yet released",
    readIosPlan: "Read the iOS technical path",
    roadmapKicker: "What comes next",
    roadmapTitle: "Make the useful path solid, then make it useful to more people.",
    fullRoadmap: "Full roadmap",
    roadmap1Title: "Shipping and stability",
    roadmap1Body: "iOS device quality gate, Google Play production review, mainland APP filing, and the first store listings.",
    statusNow: "Now",
    roadmap2Title: "Native prototype validation",
    roadmap2Body: "A native Swift prototype has ReplayKit capture, voice, and a pointer lens; open defects, device validation, and App Store review remain.",
    statusNext: "Next",
    roadmap3Title: "Domestic and overseas variants",
    roadmap3Body: "Domestic free and Google Play overseas paid editions: APP filing, privacy disclosures, signing, and store materials.",
    statusPlanned: "Planned",
    roadmap4Title: "Feasibility and AppGallery",
    roadmap4Body: "Do not claim availability or a launch date until screen capture, WebRTC, and the pointer lens pass on real devices.",
    statusResearch: "In validation",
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
    downloadIntro: "The official Android build includes the signaling service, so it works out of the box. Advanced users can still switch to self-hosting.",
    downloadPublicTag: "Official Android build",
    downloadPublicTitle: "Download the APK — ready out of the box",
    downloadPublicBody: "The official signaling service is built in; no server setup is needed. Advanced users can still self-host.",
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
    downloadOfficialTag: "Official Android build",
    downloadOfficialBody: "The official Android release includes the signaling service, so it works out of the box. Advanced users can still switch to self-hosting.",
    downloadNote: "The public repository contains no official signaling endpoint or TURN credentials. The official Android build includes the service; advanced users can still self-host.",
    starAria: "Star the project on GitHub",
    shareOnX: "Share on X",
    pressKit: "Press kit",
    brandGuide: "Brand",
    footerPrivacy: "Privacy Policy"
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
