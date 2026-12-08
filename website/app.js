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
    heroTitleA: "指一下，",
    heroTitleB: "比说十遍更清楚。",
    heroLede: "远程教家人用手机时，看见她的屏幕，直接指在那一格上。只指，不控制；痕迹 3 秒后消失。",
    viewGithub: "查看 GitHub",
    seeRoadmap: "看下一步做什么",
    proofNoControl: "不远程控制",
    proofNoRecording: "不录像",
    proofNoAccount: "不需要账号",
    imgLearner: "她只需要两步",
    imgHome: "两个选择，没有多余入口",
    annotationNote: "指在这里 · 3 秒后消失",
    howKicker: "一次完整的帮助",
    howTitle: "从“我不会”到“我会了”，只多一个步骤。",
    step1Title: "她说：我不会",
    step1Body: "打开指一下，点绿色按钮，得到一个 6 位数字。她随后切回真正要操作的 App。",
    step2Title: "你输入数字",
    step2Body: "输入 6 位数字后自动连接。你看到她的屏幕，也能听见她说话。",
    step3Title: "你直接指",
    step3Body: "拖动是一笔，轻点是一个脉冲圈。不用解释“上面那个、右边一点”，指给她看即可。",
    originKicker: "它从哪里来",
    originQuote: "“是点上面那个，还是下面那个？”",
    originBody: "指一下不是从“远程控制”开始的，而是从一次怎么都教不会的电话开始的。电话里，我看不到妈妈的屏幕；她也不知道我刚才说的到底对应哪一个按钮。操作很小，着急却是真的。",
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
    footerLicense: "MIT License"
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
    imgLearner: "Two steps for the person asking",
    imgHome: "Two choices, no extra navigation",
    annotationNote: "Point here · gone in 3 seconds",
    howKicker: "One complete help session",
    howTitle: "From “I don't know” to “I've got it” with one extra step.",
    step1Title: "She says: I need help",
    step1Body: "Open pointat, tap the green button, and receive a six-digit code. Then return to the app she actually needs.",
    step2Title: "You enter the code",
    step2Body: "The app connects automatically after six digits. You can see her screen and hear her voice.",
    step3Title: "You point directly",
    step3Body: "Drag to draw a line or tap for a pulse. No more “the one above, a little to the right.” Just show her.",
    originKicker: "Where it began",
    originQuote: "“Is it the top one or the bottom one?”",
    originBody: "pointat did not begin with remote control. It began with a call that would not land. I could not see my mother's screen, and she could not tell which button I meant. The task was small; the frustration was real.",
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
    footerLicense: "MIT License"
  }
};

const fallbackLanguage = "zh";
const storedLanguage = localStorage.getItem("pointat-language");
const queryLanguage = new URLSearchParams(window.location.search).get("lang");
const initialLanguage = queryLanguage === "en" || storedLanguage === "en" ? "en" : fallbackLanguage;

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
    ? "指一下 · pointat"
    : "pointat · Point once, help clearly";

  const description = language === "zh"
    ? "指一下 pointat 是一个开源 Android 远程指点工具：看见家人的屏幕，直接指给她看。只指，不控制；不录像；3 秒后消失。"
    : "pointat is an open-source Android tool for helping family remotely: see their screen and point directly at the next step. No control, no recording, three-second marks.";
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

applyLanguage(initialLanguage);
