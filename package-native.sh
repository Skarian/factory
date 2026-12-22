#!/usr/bin/env bash
set -euo pipefail
docker run --rm --network none --entrypoint tar factory -C /usr/local -czf - \
  LICENSE bin/node bin/pi lib/node_modules/@mariozechner/pi-coding-agent > factory-linux-x64.tar.gz
docker run --rm -i --network none -w /opt/pi debian:12-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c \
  bash -euo pipefail -c '
tar -xzf -
export PATH=/opt/pi/bin:$PATH PI_SKIP_VERSION_CHECK=1
bin/pi --version
bin/node --input-type=module -e "
  import { createReadTool } from \"./lib/node_modules/@mariozechner/pi-coding-agent/dist/index.js\"
  const result = await createReadTool(process.cwd()).execute(\"check\", {path: \"/etc/hostname\"})
  process.stdout.write(result.content[0].text)
" | cmp - /etc/hostname
' < factory-linux-x64.tar.gz
