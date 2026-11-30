---
feature: 2026-11-29-blog-bootstrap
status: pass
created: 2026-11-29
verified_at: 2026-11-29
commit: 5a3913d
---

# 个人博客首页骨架 验证报告

## 1. 验证范围

- 新增站点文件：`index.html`、`assets/style.css`、`scripts/check-site.sh`。
- 项目自检命令 `sh scripts/check-site.sh`（`.skillgate/done.yaml` 的 `tests-pass` 门禁）。
- 真实运行：本地 HTTP 服务下页面与样式可访问。
- 不属于本次范围：GitHub Pages 线上部署（需要 push 后由平台构建，本阶段只验证本地静态站点）。

## 2. 执行记录

| # | 验证项 | 命令 | 退出码 | 结果 |
|---|---|---|---|---|
| V1 | 站点自检正常路径 | `sh scripts/check-site.sh` | 0 | pass，输出 `site check OK (files: index.html assets/style.css README.md)` |
| V2 | 引用缺失资源应被拦截 | 临时把样式引用改为 `assets/missing.css` 后 `sh scripts/check-site.sh` | 1 | pass（脚本输出 `broken local reference` 并 FAILED，已还原） |
| V3 | 占位符应被拦截 | 临时向 `index.html` 追加 `TODO` 注释后 `sh scripts/check-site.sh` | 1 | pass（脚本输出 `placeholder text found` 并 FAILED，已还原） |
| V4 | 本地 HTTP 真实运行 | `python3 -m http.server 8124` + `curl` | 0 | pass：`/` 返回 200，`/assets/style.css` 返回 200，`/nope` 返回 404 |
| V5 | HTML 结构 | `grep -c '<h1>' index.html` | 0 | pass：1 个 `<h1>`，页面有标题/写作/链接/页脚区块 |
| V6 | 无外部依赖/CDN | `grep -cE '<script\|cdn\.\|fonts\.googleapis' index.html` | 0 | pass：0 个外部脚本/CDN 引用；仅 2 个指向 GitHub 的正常外链 |
| V7 | 空白错误 | `git diff --check HEAD` | 0 | pass |
| V8 | 脚本语法 | `sh -n scripts/check-site.sh` | 0 | pass |

## 3. 失败项（如有）

无。V2/V3 的 exit 1 是预期的反向验证，验证后文件均已还原并通过自检。

## 4. 残留风险

- GitHub Pages 线上生效依赖 push 后平台构建；合并到 `main` 后需要 1–2 分钟并清理缓存才能看到新版。
- 自检脚本只检查 `index.html` 的直接引用，不递归检查 CSS 内 `url()`；当前 CSS 无外部资源引用，风险可接受。
- 页面内容是占位文案（「文章正在筹备中」），上线前可按需替换，不属于占位符检查的拦截对象。

## 5. 结论

**pass**。站点骨架可本地真实访问，自检脚本对三类问题（缺文件、坏引用、占位符）均能拦截，满足设计验收标准。
