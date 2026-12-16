#!/usr/bin/env bash
set -euo pipefail
net=$(docker network create --internal "factory-$$")
trap 'if [[ -n ${model:-} ]]; then docker rm -fv "$model" >/dev/null; fi; docker network rm "$net" >/dev/null' EXIT
model=$(docker run -d -e OLLAMA_CONTEXT_LENGTH=32768 ollama/ollama@sha256:a5409cb903d30f9cd67e9f430dd336ddc9274e16fd78f75b675c42065991b4fd)
until docker exec "$model" ollama list >/dev/null; do docker inspect -f '{{.State.Running}}' "$model" | grep -qx true; sleep 1; done
docker exec "$model" ollama pull qwen2.5:0.5b
docker network connect --alias model "$net" "$model"
docker network disconnect bridge "$model"

hostname="factory-$$"
docker run --rm --hostname "$hostname" --network "$net" --read-only --tmpfs /tmp \
  --cap-drop ALL --security-opt no-new-privileges "$1" --mode json \
  -p 'Use the read tool to read /etc/hostname and reply with its exact contents.' |
  jq -se --arg host "$hostname" 'any(.[]; .type == "tool_execution_end" and .toolName == "read"
    and .isError == false and .result.content[0].text == ($host + "\n"))'
