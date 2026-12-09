#!/bin/sh
set -eu
# Python must receive Docker's stop signal directly so it can flush game data.
rm -f /tmp/.X99-lock /tmp/.X11-unix/X99
Xvfb :99 -screen 0 1280x720x24 -nolisten tcp &
export DISPLAY=:99
exec python3 /repo/tools/local/serve.py
