#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.pub-cache/bin:$HOME/go/bin:$PATH"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/../../proto"
buf generate --template ../mobile/tool/buf.gen.dart.yaml
echo "Generated Dart protos in mobile/lib/gen"
