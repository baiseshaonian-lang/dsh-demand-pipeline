#!/usr/bin/env bash
# 把仓库里的 skill 同步到 DSH 运行时目录（幂等，可重复执行）。
# 用法：./scripts/sync-skill.sh
# 目标可用 DSH_SKILLS_DIR 覆盖，默认 ~/.dsh/skills/demand-pipeline。
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src="$here/skill"
dst="${DSH_SKILLS_DIR:-$HOME/.dsh/skills/demand-pipeline}"

if [[ ! -f "$src/SKILL.md" ]]; then
  echo "未找到 $src/SKILL.md" >&2
  exit 1
fi

mkdir -p "$dst"
cp -R "$src/." "$dst/"
echo "synced: $src -> $dst"
