---
feature: 2026-11-29-blog-bootstrap
status: implemented
created: 2026-11-29
author: DSH
archived: 2026-11-29
---

# 个人博客首页骨架（GitHub Pages）

## 1. 功能概述

给 `wuruiwork.github.io` 建一个可直接发布的静态首页骨架：一个能打开的个人主页 + 一份站点自检脚本，
让「改内容 → 本地自检 → push main → GitHub Pages 生效」这条链路跑通。

- 目标：打开 `https://wuruiwork.github.io/` 能看到个人介绍、GitHub 入口和后续文章区占位。
- 价值：把空仓库变成可部署的最小站点，同时给项目一个真实可用的 `tests-pass` 命令（自检脚本）。
- 成功标准：
  1. 首页在无构建、无外部依赖的情况下可直接打开（本地 `python3 -m http.server` 与 GitHub Pages 表现一致）。
  2. `sh scripts/check-site.sh` 通过，能拦住「必需文件缺失 / 引用的本地资源不存在 / 残留 TODO 占位」三类问题。
  3. 不引入构建工具、JS 框架或第三方 CDN。

## 2. 使用场景

- 用户：博客作者（wuruiwork）。日常新增/修改页面内容后，先本地自检再推送。
- 触发条件：需要首页可访问、或想调整站点结构时。
- 主流程：改 `index.html` / `assets/style.css` → 本地起静态服务预览 → `sh scripts/check-site.sh` → 推送 main。
- 异常场景：资源路径写错（自检脚本报错）；GitHub Pages 缓存导致短时间不生效（等待 1–2 分钟）。

## 3. 技术方案

### 3.1 架构设计

纯静态站点，目录即站点根：

```
index.html            首页（语义化结构 + 少量内联内容）
assets/style.css      全站样式（响应式、深浅色适配）
scripts/check-site.sh 站点自检脚本（仅 bash + 标准 Unix 工具，无 node 依赖）
```

GitHub Pages 直接托管 `main` 分支根目录，不需要构建流程；使用 `.nojekyll` 可选，本 feature 不加，
GitHub Pages 对纯静态文件默认按静态托管处理。

### 3.2 关键决策

- **纯静态 HTML/CSS，不用 Jekyll/Hexo**：个人站点零依赖优先，内容和样式都是可读的普通文件；后续要加博客文章目录时再决定是否引入生成器。
- **自检脚本用 POSIX sh**：避免博客项目绑定 Node/Python 运行时，`sh scripts/check-site.sh` 在任何 macOS/Linux 上都能跑。
- **不写邮箱等个人信息**：首页只放 GitHub 链接和「文章筹备中」文案，其余占位内容不写进页面，避免误发布。
- **替代方案**：GitHub Pages 的 Jekyll 主题（依赖平台默认主题，样式不可控）放弃；静态站点生成器（引入构建链）本轮不做。

### 3.3 影响范围

- 新增：`index.html`、`assets/style.css`、`scripts/check-site.sh`。
- 修改：无（README 保持现状，后续单独整理）。
- 兼容性：不影响仓库现有内容；`.gitignore`、`.claude/flows/`、`.skillgate/` 由流程初始化产生，随本 feature 的 plan 阶段提交一并入库。
- 无数据库/schema/权限/缓存变更。

## 4. 实现步骤

1. 新建 `assets/style.css`：基础重置、排版、响应式布局、`prefers-color-scheme` 深浅色。
2. 新建 `index.html`：`<head>` 引用 `assets/style.css`，`<main>` 内放置：
   - 标题（wuruiwork / rui.wu）
   - 一句简介
   - 链接列表：GitHub 主页
   - 「文章筹备中」区块
3. 新建 `scripts/check-site.sh`：
   - 必需文件存在：`index.html`、`assets/style.css`、`README.md`。
   - `index.html` 引用的本地 `href`/`src` 路径存在。
   - 文档中不出现占位符：`TODO`、`Lorem ipsum`、`[待填]`。
   - 全部通过输出 `site check OK`，任一失败输出具体原因并 exit 1。
4. 自检：`sh scripts/check-site.sh` 通过；再用 `python3 -m http.server` 打开首页目视确认。

## 5. 测试策略

- 正常路径：`sh scripts/check-site.sh` 在完整站点上输出 `site check OK` 并 exit 0。
- 错误路径：临时把 `index.html` 中的样式引用改成 `assets/missing.css`，脚本应报错并 exit 1；改回后恢复通过。
- 边界值：`index.html` 引用外链（`https://`、`mailto:`、`#anchor`）时不应被误判为本地资源缺失。
- 回归风险：首页内容调整后 `check-site.sh` 仍应通过；新增页面时视觉风格保持一致。
- 可通过 HTTP 验证：`python3 -m http.server 8000` 后访问 `/`，确认 200 且样式加载。

## 6. 风险和回滚

- 风险：GitHub Pages 对根目录静态文件直接生效，误提交占位内容会公开可见；由自检脚本的占位符检查兜底。
- 风险：`check-site.sh` 的正则过严会误报合法外链；实现时只检查相对路径，跳过 `http(s):`、`mailto:`、`#`、`/` 开头路径。
- 回滚：删除三个新增文件即可；流程产物在 `docs/specs/` 下保留。

## 7. 后续优化

- 加文章列表/归档页（确定内容组织方式后再引入静态生成器或手写列表）。
- 加 SEO meta、Open Graph 预览图、favicon。
- 加 GitHub Actions：push main 时跑 `scripts/check-site.sh`（本轮不加，避免 setup-node 依赖）。

## 8. 实现记录（implement 轮）

- 新增：`index.html`、`assets/style.css`、`scripts/check-site.sh`。
- 自检：`sh scripts/check-site.sh` → `site check OK`；临时改坏样式引用后 exit 1，恢复后通过。
- 本地 HTTP：`python3 -m http.server` 下 `/` 与 `/assets/style.css` 均返回 200。
- 与设计的差异：无。

