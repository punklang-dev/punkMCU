#!/usr/bin/env bash
# Launch punkMCU Studio 1.0 (100% pure punk native X11 IDE, 0 Java/Electron/Python/libc!)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
if [ ! -x "$ROOT/punkmcu_studio" ] || [ "$ROOT/punkmcu_studio.pnk" -nt "$ROOT/punkmcu_studio" ]; then
  ../punk punkmcu_studio.pnk punkmcu_studio
  chmod +x punkmcu_studio
fi
AUTH="${XAUTHORITY:-$HOME/.Xauthority}"
exec ./punkmcu_studio "$AUTH"
