#!/bin/bash
# Regenerates the extgen glue on the Mac mini (extgen runs there: ~/tools/extgen/extgen) and copies the generated
# files back. Run from Git Bash on the laptop:   bash tools/extgen.sh
# Sends spec.gmidl, config.json and the extension .yy; brings back only generated files (never src/ or the
# hand-written Java class), then refreshes the HTML5 file's function list (tools/gen_project.py).
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REMOTE='~/Github/GMSyphon'
EXTREL=source/GMSyphon_gml/extensions/GMSyphon
cd "$ROOT"
tar cf - "$EXTREL/source/spec.gmidl" "$EXTREL/source/config.json" "$EXTREL/GMSyphon.yy" |
    ssh -o BatchMode=yes macmini "mkdir -p $REMOTE && cd $REMOTE && tar xf - && cd $EXTREL/source && ~/tools/extgen/extgen --config config.json | tail -3"
ssh -o BatchMode=yes macmini "cd $REMOTE && tar cf - $EXTREL/source/code_gen $EXTREL/source/CMakeLists.txt $EXTREL/source/CMakePresets.json \
    $EXTREL/source/cmake $EXTREL/source/extgen.schema.json $EXTREL/source/config.json \
    $EXTREL/injections $EXTREL/GMSyphon.yy source/GMSyphon_gml/scripts/GMSyphon_API/GMSyphon_API.gml \
    source/GMSyphon_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml docs/extgen_docs.js" | tar xf -
python "$ROOT/tools/gen_project.py"
