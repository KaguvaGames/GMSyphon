#!/bin/bash
# Copies the repo (without .git and build output) to the Windows PC: C:\gmx\gmsyphon\GMSyphon
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
tar cf - --exclude=.git --exclude=out --exclude='*.dll' --exclude='*.dylib' --exclude='*.zip' . |
    ssh -o BatchMode=yes windowspc "powershell -NoProfile -Command \"New-Item -ItemType Directory -Force C:\gmx\gmsyphon\GMSyphon | Out-Null; Set-Location C:\gmx\gmsyphon\GMSyphon; tar xf -\""
