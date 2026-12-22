#!/usr/bin/env bash
set -euo pipefail
docker run --rm --network none --entrypoint tar factory -C /usr/local -czf - \
  bin/node bin/pi lib/node_modules/@mariozechner/pi-coding-agent > factory-linux-x64.tar.gz
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
tar -xzf factory-linux-x64.tar.gz -C "$dir"
export PATH=$dir/bin:$PATH PI_SKIP_VERSION_CHECK=1
cd "$dir"
bin/pi --version
bin/node --input-type=module -e '
  import { createReadTool } from "./lib/node_modules/@mariozechner/pi-coding-agent/dist/index.js"
  const result = await createReadTool(process.cwd()).execute("check", {path: "/etc/hostname"})
  process.stdout.write(result.content[0].text)
' | cmp - /etc/hostname
