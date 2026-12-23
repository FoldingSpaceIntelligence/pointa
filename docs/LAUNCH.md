# 指点一下 · 冷启动与推广方案（0 预算）

> 目标：用一条 X thread + 一支 40 秒视频，把「远程教爸妈用手机」这个具体场景讲清楚，换来第一批真实用户、设备反馈和贡献者。

---

## 1. 一句话定位

**中文**：指点一下是一个开源的 Android 远程指点工具：看见家人的屏幕，直接指给她看。只指，不控制；痕迹 3 秒消失；可以自己部署。

**English**：pointa is an open-source Android app for helping family remotely: see their screen, talk, and point at the next step. Pointing only, no control. Every mark fades in three seconds. The official build works out of the box; self-hosting remains optional.

**只打三句话**（所有物料反复重复）：

1. **只指，不控制** —— 没有无障碍服务，不替她点，不接管手机。
2. **3 秒消失** —— 不留历史、不录像，轻到没有负担。
3. **开源、可自建** —— 没有账号，服务器只转发 SDP/ICE，隐私可以自己掌握。

**不要打**：全平台、免费远程控制、替代 TeamViewer、AI 助手。现在都不是。

---

## 2. 人群与渠道

| 人群 | 痛点 / 动机 | 在哪里 | 内容形态 |
|---|---|---|---|
| **A. 异地子女 / 留学生 / 科技从业者**（主） | 爸妈学不会手机，电话里说不清 | X、小红书、视频号、抖音、B站 | 40 秒故事视频 + 截图 |
| **B. Android / 开源 / 自托管开发者** | 想看实现、想自己部署、反感大厂远程控制 | GitHub、Hacker News、Reddit、V2EX | 技术 thread、架构图、self-host 指南 |
| **C. 数字包容 / 适老化 / 无障碍关注者** | 想让老人少一点数字门槛 | 少数派、公益/媒体、X | 长文、设计原则、访谈 |
| **D. 客服 / 远程支持 / 教育工具从业者** | 现有工具太重、太侵入 | X、HN、LinkedIn | 对比与边界说明 |

**核心洞察**：这不是一个「工具发布」，是一个「我也遇到过」的故事。视频先让人认领这个场景，再给工具。

---

## 3. 倒计时（T-7 → T+14）

### T-7：把「可被传播」的地基做完

- [ ] GitHub Release：单一官方 APK + `.sha256` + 发布说明（必须能直接下载，不能让用户去翻 `dist/`）
- [ ] README 首屏：一句话 + 40 秒视频/GIF + 两张截图 + `Download / Self-host` 两个链接
- [ ] 官网部署：`website/` 的 demo、download、press、OG/X header 上线
- [ ] X 账号：头像、横幅（`website/assets/x-header.png`）、bio、置顶
- [ ] 联系入口：GitHub Issues 标注「媒体 / press」；X 私信
- [ ] `docs/SERVER.md` 的 self-host 路径在公网可访问

### T-5：拍视频

- [ ] 两台真机（她的手机 + 你的手机），真实共享/连接/指点
- [ ] 录屏：她的「我不会 → 6 位数字」；你的「输入 → 看屏 → 画圈 → 3 秒消失」
- [ ] 竖版 40 秒（X / 小红书 / 抖音 / 视频号）+ 横版 2 分钟（B站 / YouTube）
- [ ] 中英文字幕；封面图；标题 3 个备选

### T-3：写内容

- [ ] X thread（英文 + 中文，见第 5 节）
- [ ] HN `Show HN`、Reddit、V2EX、少数派 的版本（见第 7 节）
- [ ] 官网 demo 区替换成视频（见第 9 节）
- [ ] 媒体资料页 `press.html` 核对

### T-1：完整彩排

- [ ] 两台手机按视频流程走一遍，确认没有设置页/隐私内容入镜
- [ ] `/health`、`/ice`、TURN 日志正常
- [ ] 官网移动端 375 / 390 / 768 检查
- [ ] X thread 定时/草稿；HN/Reddit/V2EX 文案就绪

### T-0：发布日（建议 21:00–23:00 CST / 09:00–11:00 ET）

- [ ] 21:00 发 X thread（第 1 条带视频）
- [ ] 21:10 发小红书 / 视频号 / 抖音（竖版）
- [ ] 22:00 发 HN `Show HN`
- [ ] 22:30 发 Reddit（按版规）
- [ ] 23:00 发 V2EX「分享创造」
- [ ] 接下来 4 小时：**逐条回复**，不吵架，不删差评，承认限制

### T+1 → T+3

- [ ] 把「设置页会挡住悬浮层」等高频问题做成一条 FAQ 帖
- [ ] 收集设备型号/系统版本，建 compatibility issue
- [ ] 发第二支短内容：一个细节（3 秒为什么是 3 秒 / 为什么不做远程控制）
- [ ] 少数派/媒体投递（T+3）

### T+7 / T+14

- [ ] 复盘：曝光 → 点击 → 下载 → 真实连接 的漏斗
- [ ] 发「第一周我们学到什么」；@ 贡献者
- [ ] 把设备反馈变成 v0.10 的 issue/PR
- [ ] 决定是否做第二支视频（真实用户故事）

---

## 4. 素材清单

| 素材 | 位置 | 状态 |
|---|---|---|
| 官网 demo（可循环 3 秒动画） | `website/index.html#demo` | ✅ 已上线 |
| 官网下载区 | `website/index.html#download` | ✅ 已上线 |
| 媒体资料页 | `website/press.html` | ✅ 已上线 |
| 社交分享图 1200×630 | `website/assets/og-launch.png` | ✅ 已生成 |
| X 头图 1500×500 | `website/assets/x-header.png` | ✅ 已生成 |
| 截图（首页/共享确认/悬浮窗引导） | `website/assets/home.jpg`、`learner.jpg`、`overlay-guide.jpg` | ✅ v1.0.4 截图 |
| 40 秒竖版视频 | 待拍 | ⏳ 用户 |
| 2 分钟横版视频 | 待拍 | ⏳ 用户 |
| X thread 文案 | 本文第 5 节 | ✅ 草稿 |
| HN/Reddit/V2EX/少数派 文案 | 本文第 7 节 | ✅ 草稿 |
| README 首屏视频/GIF | `README.md` | ⏳ 视频后替换 |
| Release APK + SHA | GitHub Releases | ⏳ 需上传 |

---

## 5. X thread（英文 / 中文）

### 英文（9 条）

**1/9**
> My mom is 62. She can't use her phone. On a video call I can see her screen — but I can't point.
>
> So I built pointa: she shows a 6-digit code, I see her screen, talk to her, and draw. Every mark disappears in 3 seconds.
>
> You can point. You can't tap.
>
> Open source. 🎬 40s:

**2/9**
> [视频]

**3/9**
> The options today all feel wrong:
>
> – remote control: too much trust, too much power
> – voice instructions: "the one above, a little to the right" never lands
> – screen sharing alone: I can see, but I can't point
>
> pointa is the smallest thing that works.

**4/9**
> How it works:
>
> 1. She taps "I need help" → Android shows the screen-sharing consent → 6-digit code
> 2. I enter the code → her screen + voice
> 3. I draw a line or tap a pulse → it fades in 3 seconds
>
> She stays in control the whole time.

**5/9**
> The rules I refuse to break:
>
> – no accessibility service
> – no remote taps or typing
> – no account, no contact list, no device list
> – no recording, no history
> – the server only pairs codes and relays SDP/ICE
>
> "Help" should not mean "take over".

**6/9**
> Why 3 seconds?
>
> Long enough to see it. Short enough that it never becomes a record, a screenshot, or a trace. The point is to guide, not to leave a mark.
>
> The calm is the feature.

**7/9**
> The honest limits:
>
> – Android hides overlays above the system Settings on some devices (a platform limit)
> – iOS is still a native prototype with open defects; not on the App Store yet
> – self-hosting a signaling server + TURN remains available for advanced users
> – tested on physical Android devices; more vendor reports welcome

**8/9**
> pointa is MIT-licensed.
>
> – repo: github.com/FoldingSpaceIntelligence/pointa
> – self-host guide: docs/SERVER.md
> – public APK: Releases (official build with custom-server option)
>
> If you have a parent who asks "which button?", this is for you.

**9/9**
> I made this for my mom. Last week she said "会了" without me touching her phone.
>
> That's the whole product.
>
> Star / try / tell me which device you're on. 🙏

### 中文（8 条，适配 X / 微博 / 小红书长文）

**1/8**
> 我妈 62 岁，学不会用手机。
>
> 视频通话里我能看见她的屏幕，但我没法指给她看。
>
> 所以我做了「指点一下」：她点「我不会」拿到 6 位数字，我输进去看见她的屏幕、说话、画圈。每一笔 3 秒后消失。
>
> 只能指，不能替她点。开源。🎬 40 秒：

**2/8**
> [视频]

**3/8**
> 现在的方案都不对：
>
> – 远程控制：信任太重、权限太大
> – 电话指挥：「上面那个、右边一点」永远说不清
> – 只共享屏幕：我能看见，但指不了
>
> 指点一下只做最小的那件事。

**4/8**
> 怎么用：
>
> 1. 她点「我不会」→ 系统共享授权 → 6 位数字
> 2. 我输入数字 → 看见她的屏幕、听见她说话
> 3. 我画一笔或点一下 → 3 秒后消失
>
> 她全程自己操作。

**5/8**
> 我坚持的边界：
>
> – 不申请无障碍
> – 不远程点击、不替她输入
> – 不要账号、通讯录、设备列表
> – 不录像、不留历史
> – 服务器只配对和转发 SDP/ICE
>
> 帮助不等于接管。

**6/8**
> 为什么是 3 秒？
>
> 够看见，又短到不会变成记录。指点的意义是引导，不是留痕。

**7/8**
> 诚实的限制：
>
> – 部分 Android 系统设置页会盖住悬浮层（平台限制）
> – iOS 原生原型仍在验证、有开放缺陷，尚未上架
> – 高级用户可以自行部署信令 + TURN，官方包可直接使用
> – 真机验证过，欢迎更多机型反馈

**8/8**
> MIT 开源：
>
> 仓库 github.com/FoldingSpaceIntelligence/pointa
> 自建 docs/SERVER.md
> 公开 APK 在 Releases
>
> 「给爸妈的手机，留一点耐心。」🙏

---

## 6. 短视频脚本

### A. 竖版 40 秒（X / 小红书 / 抖音 / 视频号）

| 时间 | 画面 | 声音 / 字幕 |
|---|---|---|
| 0–2s | 黑底白字 | 字幕：**我妈 62 岁，学不会用手机。** |
| 2–6s | 她的手机 + 通话界面 | 你说：点右上角。她说：哪个右上角？（字幕） |
| 6–9s | 她的手机：点「我不会」→ 6 位数字 | 字幕：她只需要这一步 |
| 9–12s | 你的手机：输入 6 位数字 | 字幕：输进去，自动连上 |
| 12–20s | 她的屏幕（真实录屏）+ 你的手指画圈 | 你说：点这里。圈 3 秒后消失 |
| 20–26s | 特写：圈停在 Gmail 上，然后淡出 | 字幕：**只指，不控制** |
| 26–32s | 她的手机：自己点开 Gmail | 她说：会了。（真实或字幕） |
| 32–38s | 品牌卡：指点一下 pointa | 字幕：开源 · Android · 可自建 |
| 38–40s | GitHub / 官网 | 字幕：给爸妈的手机，留一点耐心。 |

**必拍镜头**（每镜 3–5 秒，横竖各一版）：
1. 她的手机屏幕：点「我不会」、出现 6 位数字
2. 你的手机：输入数字、出现她的屏幕
3. 真实指点：圆圈落在目标图标上、3 秒淡出
4. 她的反应：笑/点头/说「会了」（可选，但最打动人）
5. 两台手机同框（俯拍），交代「两个手机，一个 App」

**拍摄建议**：
- 自然光，桌面干净，只留两台手机和一杯水
- 手机录屏用系统自带；别拍设置页/锁屏通知
- 字幕必须有无声版也能看懂
- 音乐：YouTube Audio Library 的轻钢琴；音量压到 -20dB 以下
- 封面：她的手机 + 大标题「我妈学不会用手机」

### B. 横版 2 分钟（B站 / YouTube）

1. 0:00–0:15 开场：场景（电话指挥失败）
2. 0:15–0:40 演示：6 位数字 → 看屏 → 画圈 → 3 秒消失
3. 0:40–1:05 为什么：只指不控制、3 秒、无账号
4. 1:05–1:30 技术：WebRTC、Node 信令、TURN、自建
5. 1:30–1:50 诚实限制：Settings 遮挡、iOS、自建门槛
6. 1:50–2:00 开源 CTA：GitHub / Star / 设备反馈

---

## 7. 社区分发

| 渠道 | 内容 | 注意 |
|---|---|---|
| **Hacker News** | `Show HN: Pointat – Open-source Android app to point on a parent's screen` | 用个人口吻；别营销腔；评论区认真回答限制 |
| **Reddit r/Android** | 故事 + 视频 + repo | 先看版规，避免 self-promo 被封 |
| **r/opensource / r/selfhosted** | 技术角度 + self-host 指南 | 强调无账号、可自建 |
| **V2EX「分享创造」** | 中文故事 + 视频 + repo | 标题具体，别标题党 |
| **少数派** | 长文：设计原则 + 技术 + 边界 | 走投稿流程，附截图 |
| **小红书** | 40 秒竖版 + 「教爸妈用手机」 | 标题用场景，不用「开源」 |
| **B站 / 视频号 / 抖音** | 竖版/横版视频 | 标题：我妈学不会用手机，我做了个 App |
| **Product Hunt** | 可选，免费 launch | 需要提前准备 tagline、gallery、maker 评论 |

**发布顺序**：X 先（故事）→ HN（技术）→ Reddit（社区）→ V2EX（中文开发者）→ 小红书/短视频（场景人群）→ 少数派（深度）。

---

## 8. 指标

**第一周看**：
- X：thread 曝光、视频播放、repo 点击
- GitHub：stars、forks、release downloads、issues
- 官网：访问、download 点击、demo 播放
- 视频：完播率、评论里「我也需要」

**目标（务实）**：100–300 stars、50–200 次下载、3–5 个真实设备反馈、1–2 个媒体/社区转载。

**不要看**：一天内的涨跌；X 的算法波动。

---

## 9. 把视频放进官网

拿到竖版/横版 MP4 后，放到 `website/assets/demo.mp4`（可选 `demo-poster.jpg` 封面），把 `#demo` 里的 `.demo-visual` 上面加：

```html
<video class="demo-video" controls playsinline poster="assets/demo-poster.jpg">
  <source src="assets/demo.mp4" type="video/mp4">
</video>
```

或在 `#demo` 右侧加 B站/YouTube iframe。改动后重新部署 `website/`（Docker/Dokploy，见 `website/README.md`）。

---

## 10. 风险与边界

1. **不要承诺远程控制**：产品故意不做；被问就回答「只指，不控制」。
2. **Settings 遮挡**：部分 Android 系统设置页会盖住悬浮层；视频里避开，FAQ 里承认。
3. **iOS**：原生原型在验证中、仍有开放缺陷，尚未上架；不要暗示即将支持。
4. **自建门槛**：官方包可以直接使用，自建信令 + TURN 是给高级用户的可选路径；不要把它说成唯一的下载方式。
5. **隐私/安全审查**：所有权限、服务器职责、TURN 中继要能一句话说清。
6. **商店/备案**：中国大陆应用商店和 APP 备案是另一条线，见 `docs/STORE.md`，别混进这次发布。
7. **社区规则**：HN/Reddit/V2EX 都反感硬广；用「我做了个东西，想听反馈」的姿态。

---

## 11. 0 预算工具

- 剪辑：CapCut（免费）/ 剪映
- 封面/图：Canva 免费版 / 本文的 HTML 卡片（`scripts/social/`）
- 录屏：手机自带 / OBS
- 网站：已有 Dokploy；静态资源直接走 `website/`
- 音乐：YouTube Audio Library（注意署名）
- 分发：X、GitHub、HN、Reddit、V2EX、小红书、B站、视频号（全免费）

---

## 12. 一句话总结

**先让人看见那通教不会的电话，再让他们看见 3 秒后消失的圈。**
