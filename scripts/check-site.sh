#!/bin/sh
# 站点自检：必需文件、本地资源引用、占位符。
# 用法：sh scripts/check-site.sh
# 通过输出 "site check OK" 并 exit 0；失败输出原因并 exit 1。
set -eu

cd "$(dirname -- "$0")/.."

fail=0

report() {
  printf 'site check: %s\n' "$1" >&2
  fail=1
}

# 1. 必需文件
required_files="index.html assets/style.css README.md"
for f in $required_files; do
  [ -f "$f" ] || report "missing required file: $f"
done

# 2. index.html 引用的本地资源必须存在（跳过外链、锚点、绝对路径、data URI）
index_refs=""
if [ -f index.html ]; then
  index_refs=$(grep -oE '(href|src)="[^"]+"' index.html \
    | sed -E 's/^(href|src)="//; s/"$//' || true)
fi
old_ifs=$IFS
IFS='
'
for ref in $index_refs; do
  case "$ref" in
    http://*|https://*|mailto:*|tel:*|'#'*|'/'*|data:*|javascript:*) continue ;;
  esac
  if [ ! -e "$ref" ]; then
    report "broken local reference: $ref (from index.html)"
  fi
done
IFS=$old_ifs

# 3. 不残留占位符
placeholder_pattern='TODO|Lorem ipsum|\[待填\]'
for f in index.html assets/style.css README.md; do
  [ -f "$f" ] || continue
  if grep -Eq "$placeholder_pattern" "$f"; then
    report "placeholder text found in $f"
  fi
done

if [ "$fail" -ne 0 ]; then
  printf 'site check FAILED\n' >&2
  exit 1
fi

printf 'site check OK (files: %s)\n' "$required_files"
