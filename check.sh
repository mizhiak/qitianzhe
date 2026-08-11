#!/bin/bash
# 《窃天者》章节硬指标检查（写完每章跑一遍）
# 用法:
#   ./check.sh "发布版/卷二/第38章 第七页.txt"   # 检查单章（详细）
#   ./check.sh                                   # 检查最新修改的一章
#   ./check.sh all                               # 全书速览（每5章小检用）

cd "$(dirname "$0")" || exit 1

check_one() {
    f="$1"
    [ -f "$f" ] || { echo "找不到: $f"; return 1; }
    zi=$(python3 -c "import re,sys
lines=[l for l in open(sys.argv[1],encoding='utf-8').read().split('\n') if l.strip()]
if re.match(r'^(第\d+章|序章)',lines[0].strip()): lines=lines[1:]
print(len(re.sub(r'\s','',''.join(lines))))" "$f")
    dash=$(grep -o '——' "$f" | wc -l)
    ju=$(grep -c '^。' "$f")
    en=$(grep -cP '[a-zA-Z]' "$f")
    long=$(awk '{ gsub(/^[ \t]+|[ \t]+$/,""); if (length($0)>130) c++ } END { print c+0 }' "$f")
    printf '%s\n' "$f"
    printf '  字数(≈番茄口径): %s %s | 破折号: %s %s | 行首句号: %s %s | 英文: %s %s | 灰墙段: %s %s\n' \
        "$zi" "$([ "$zi" -ge 2000 ] && [ "$zi" -le 2900 ] && echo ✓ || echo '⚠(番茄口径2000-2900)')" \
        "$dash" "$([ "$dash" -le 4 ] && echo ✓ || echo '⚠(叙述≤3+豁免)')" \
        "$ju" "$([ "$ju" -eq 0 ] && echo ✓ || echo '⚠')" \
        "$en" "$([ "$en" -eq 0 ] && echo ✓ || echo '⚠')" \
        "$long" "$([ "$long" -eq 0 ] && echo ✓ || echo '⚠(段>130字)')"
}

if [ "$1" = "all" ]; then
    echo "=== 全书硬指标速览 ==="
    for f in 发布版/卷一/*.txt 发布版/卷二/*.txt; do
        zi=$(sed 's/[[:space:]]//g' "$f" | wc -m)
        dash=$(grep -o '——' "$f" | wc -l)
        ju=$(grep -c '^。' "$f")
        printf '%-36s 字数%-5s 破折号%-3s 行首句号%-3s\n' "$(basename "$f")" "$zi" "$dash" "$ju"
    done
    echo "=== 行首句号全书扫描 ==="
    grep -rn '^。' 发布版/ && echo '⚠ 有残留' || echo '✓ 零残留'
elif [ -n "$1" ]; then
    check_one "$1"
else
    latest=$(ls -t 发布版/卷二/*.txt 发布版/卷一/*.txt 2>/dev/null | head -1)
    echo "（未指定章节，检查最新修改: $latest）"
    check_one "$latest"
fi
