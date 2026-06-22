#!/usr/bin/env -S bash --noprofile --norc
# <swiftbar.title>Claude Usage</swiftbar.title>
# <swiftbar.version>1.1</swiftbar.version>
# <swiftbar.author>Ethan McDonnell</swiftbar.author>
# <swiftbar.desc>Claude AI usage: 5-hour session and weekly budget</swiftbar.desc>
# <swiftbar.dependencies>jq,python3</swiftbar.dependencies>

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

REAL_SCRIPT=$(python3 -c "import os; print(os.path.realpath('${BASH_SOURCE[0]}'))" 2>/dev/null)
SCRIPT_DIR="$(dirname "$REAL_SCRIPT")"
source "${SCRIPT_DIR}/../fetch-usage.sh" 2>/dev/null

usage_data=$(fetch_usage_data 2>/dev/null)
error=$(echo "$usage_data" | jq -r '.error // empty' 2>/dev/null)

if [[ -n "$error" || -z "$usage_data" ]]; then
    echo "⚡ ? | color=#888888"
    echo "---"
    echo "Error: ${error:-no data} | color=#FF4444"
    exit 0
fi

session_pct=$(echo "$usage_data" | jq -r '.sessionUsage // 0')
weekly_pct=$(echo "$usage_data"  | jq -r '.weeklyUsage // 0')
resets_at=$(echo "$usage_data"   | jq -r '.sessionResetAt // empty')
weekly_resets_at=$(echo "$usage_data" | jq -r '.weeklyResetAt // empty')

session_int=$(echo "$session_pct" | awk '{printf "%.0f", $1}')
weekly_int=$(echo "$weekly_pct"   | awk '{printf "%.0f", $1}')

usage_color() {
    local pct=$1
    if   [[ $pct -ge 80 ]]; then echo "#FF5555"   # red
    elif [[ $pct -ge 60 ]]; then echo "#FF9500"   # orange
    else echo "#30D158"                            # green
    fi
}

session_color=$(usage_color "$session_int")
weekly_color=$(usage_color "$weekly_int")

make_bar() {
    local pct=$1 filled bar=""
    filled=$(( pct * 10 / 100 ))
    for ((i=0; i<10; i++)); do
        [[ $i -lt $filled ]] && bar+="█" || bar+="░"
    done
    echo "$bar"
}

now=$(date +%s)

reset_str="–"
if [[ -n "$resets_at" ]]; then
    reset_epoch=$(python3 -c "from datetime import datetime; print(int(datetime.fromisoformat('${resets_at}'.replace('Z','+00:00')).timestamp()))" 2>/dev/null)
    if [[ -n "$reset_epoch" ]]; then
        diff=$(( reset_epoch - now ))
        if   [[ $diff -le 0 ]];     then reset_str="resetting"
        elif [[ $diff -lt 3600 ]];  then reset_str="$(( diff / 60 ))m"
        elif [[ $diff -lt 86400 ]]; then reset_str="$(( diff / 3600 ))h $(( (diff % 3600) / 60 ))m"
        else reset_str="$(( diff / 86400 ))d $(( (diff % 86400) / 3600 ))h"
        fi
    fi
fi

weekly_reset_str="–"
if [[ -n "$weekly_resets_at" ]]; then
    weekly_reset_epoch=$(python3 -c "from datetime import datetime; print(int(datetime.fromisoformat('${weekly_resets_at}'.replace('Z','+00:00')).timestamp()))" 2>/dev/null)
    if [[ -n "$weekly_reset_epoch" ]]; then
        wdiff=$(( weekly_reset_epoch - now ))
        if   [[ $wdiff -le 0 ]];     then weekly_reset_str="resetting"
        elif [[ $wdiff -lt 3600 ]];  then weekly_reset_str="$(( wdiff / 60 ))m"
        elif [[ $wdiff -lt 86400 ]]; then weekly_reset_str="$(( wdiff / 3600 ))h $(( (wdiff % 3600) / 60 ))m"
        else weekly_reset_str="$(( wdiff / 86400 ))d $(( (wdiff % 86400) / 3600 ))h"
        fi
    fi
fi

session_bar=$(make_bar "$session_int")
weekly_bar=$(make_bar "$weekly_int")

# Menu bar
echo "⚡ ${session_int}% | color=${session_color}"
echo "---"

# Session row: Session  bar  98%  ·  resets 20m
printf 'Session  %s  %s%%  ·  %s | font=Menlo size=12 color=%s\n' "$session_bar" "$session_int" "$reset_str" "$session_color"

# Weekly row: Weekly   bar  30%  ·  2d 4h
printf 'Weekly   %s  %s%%  ·  %s | font=Menlo size=12 color=%s\n' "$weekly_bar" "$weekly_int" "$weekly_reset_str" "$weekly_color"

echo "---"
echo "Refresh | refresh=true"
