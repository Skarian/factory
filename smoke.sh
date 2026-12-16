#!/usr/bin/env bash
set -euo pipefail
net=$(docker network create --internal "factory-$$")
trap 'if [[ -n ${model:-} ]]; then docker rm -fv "$model" >/dev/null; fi; docker network rm "$net" >/dev/null' EXIT
# A named volume can carry the model across a firewalled VM restart.
model=$(docker run -d -v "${2:+$2:}/root/.ollama" -e OLLAMA_CONTEXT_LENGTH=4096 ollama/ollama@sha256:a5409cb903d30f9cd67e9f430dd336ddc9274e16fd78f75b675c42065991b4fd)
until docker exec "$model" ollama list >/dev/null; do docker inspect -f '{{.State.Running}}' "$model" | grep -qx true; sleep 1; done
if [[ $1 == --prepare || -z ${2:-} ]]; then
  docker exec "$model" ollama pull qwen2.5:0.5b
  if [[ $1 == --prepare ]]; then exit 0; fi
else
  docker exec "$model" ollama show qwen2.5:0.5b >/dev/null
fi
docker network connect --alias model "$net" "$model"
docker network disconnect bridge "$model"

sandbox=(--rm --read-only --tmpfs /tmp --cap-drop ALL --security-opt no-new-privileges)
hostname="factory-$$"
echo "Checking Pi's read tool without network access"
docker run "${sandbox[@]}" --network none --hostname "$hostname" --entrypoint node "$1" --input-type=module -e '
  import { createReadTool } from "/usr/local/lib/node_modules/@mariozechner/pi-coding-agent/dist/index.js"
  const result = await createReadTool(process.cwd()).execute("check", {path: "/etc/hostname"})
  process.stdout.write(result.content[0].text)
' | grep -Fx "$hostname"

echo "Checking Pi inference against the isolated model"
docker run "${sandbox[@]}" --network "$net" "$1" --system-prompt 'Reply in one sentence.' \
  -p "Say hello to $hostname." | grep '[^[:space:]]'
