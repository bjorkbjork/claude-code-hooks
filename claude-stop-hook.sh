#!/bin/bash
# Claude Code stop hook - notify when waiting for input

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

CWD=$(echo "$INPUT" | jq -r '.cwd // "unknown"')
CWD_SHORT=$(basename "$CWD")

# choose a few diff sound players. If it doesn't work for you - then identify what does and add it. 
if command -v paplay &>/dev/null; then
    paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null &
elif command -v pw-play &>/dev/null; then
    pw-play /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null &
elif command -v aplay &>/dev/null; then
    aplay /usr/share/sounds/freedesktop/stereo/bell.oga 2>/dev/null &
fi

# I'm on KDE, so I use kdialog. If you aren't, find out what your system dialog is and replace. 
# preeeeeeeeety easy
kdialog --passivepopup "Claude Code is waiting for your input" 5 \
    --title "[$CWD_SHORT] Claude Ready" \
    2>/dev/null &

exit 0
