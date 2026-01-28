#!/bin/bash
# Claude Code permission hook using yad

# you will need to install yad for this to work
# sudo pacman -S yad
# sudo apt get yad 
# if you're on a different OS, google will help you :)
 
# Written by Francois van Kempen
# francois@francoisvankempen.com
# Copyright (C) 2026    Francois van Kempen

# This program is free software; you can redistribute it and/or
# modify it under the terms of the GNU General Public License
# as published by the Free Software Foundation; either version 2
# of the License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.

INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // "Unknown tool"')
TOOL_INPUT_RAW=$(echo "$INPUT" | jq -r '.tool_input // "{}"')
CWD=$(echo "$INPUT" | jq -r '.cwd // "unknown"')
CWD_SHORT=$(basename "$CWD")

# use this to determine if we should put the path in the header
FILE_PATH=$(echo "$TOOL_INPUT_RAW" | jq -r '.file_path // .path // empty' 2>/dev/null)

if [[ -n "$FILE_PATH" ]]; then
    HEADER="<b>Claude Code wants to use: $TOOL_NAME</b>\n<i>$FILE_PATH</i>"
else
    HEADER="<b>Claude Code wants to use: $TOOL_NAME</b>"
fi

# different logic for different tools. Default to just basic pretty print
if [[ "$TOOL_NAME" == "Edit" ]]; then
    OLD_STR=$(echo "$TOOL_INPUT_RAW" | jq -r '.old_string // ""')
    NEW_STR=$(echo "$TOOL_INPUT_RAW" | jq -r '.new_string // ""')

    TOOL_INPUT=$(diff -u \
        --label "BEFORE" \
        --label "AFTER" \
        <(echo "$OLD_STR") \
        <(echo "$NEW_STR") | tail -n +3)
  
    [[ -z "$TOOL_INPUT" ]] && TOOL_INPUT="(no changes)"

elif [[ "$TOOL_NAME" == "Write" ]]; then
    CONTENT=$(echo "$TOOL_INPUT_RAW" | jq -r '.content // ""')
    TOOL_INPUT="$CONTENT"

elif [[ "$TOOL_NAME" == "Bash" ]]; then
    COMMAND=$(echo "$TOOL_INPUT_RAW" | jq -r '.command // ""')
    DESCRIPTION=$(echo "$TOOL_INPUT_RAW" | jq -r '.description // empty')
    if [[ -n "$DESCRIPTION" ]]; then
        TOOL_INPUT="# $DESCRIPTION"$'\n'"$ $COMMAND"
    else
        TOOL_INPUT="$ $COMMAND"
    fi

else
  # pretty print JSON, but remove file_path since it's in header (if it's there, ofc)
    if [[ -n "$FILE_PATH" ]]; then
        TOOL_INPUT=$(echo "$TOOL_INPUT_RAW" | jq 'del(.file_path, .path)' 2>/dev/null | jq . | sed 's/\\n/\n/g')
    else
        TOOL_INPUT=$(echo "$TOOL_INPUT_RAW" | jq . 2>/dev/null | sed 's/\\n/\n/g' || echo "$TOOL_INPUT_RAW")
    fi
fi

yad --title="[$CWD_SHORT] Claude Code Permission" \
    --text="$HEADER" \
    --text-info \
    --fontname="monospace 10" \
    --wrap \
    --width=800 --height=500 \
    --center \
    --button="Allow:0" \
    --button="Deny:1" \
    --button="Handle in CLI:2" \
    <<< "$TOOL_INPUT"


EXIT_CODE=$?

# to send the message back to the cli
case $EXIT_CODE in
    0)
        cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"allow"}}}
EOF
        ;;
    1)
        cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"deny","message":"Denied by user via yad dialog"}}}
EOF
        ;;
    *)
        exit 0
        ;;
esac
