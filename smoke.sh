#!/usr/bin/env bash
set -euo pipefail
net=$(docker network create --internal "factory-$$")
trap 'if [[ -n ${model:-} ]]; then docker rm -fv "$model" >/dev/null; fi; docker network rm "$net" >/dev/null' EXIT
model=$(docker run -d ollama/ollama@sha256:a5409cb903d30f9cd67e9f430dd336ddc9274e16fd78f75b675c42065991b4fd)
until docker exec "$model" ollama list >/dev/null; do docker inspect -f '{{.State.Running}}' "$model" | grep -qx true; sleep 1; done
docker exec "$model" ollama pull qwen2.5:0.5b
printf 'FROM qwen2.5:0.5b\nPARAMETER temperature 0\nPARAMETER num_ctx 4096\n' |
  docker exec -i "$model" sh -c 'cat >/tmp/Modelfile && ollama create qwen2.5:0.5b -f /tmp/Modelfile'
docker network connect --alias model "$net" "$model"
docker network disconnect bridge "$model"

hostname="factory-$$"
docker run --rm --hostname "$hostname" --network "$net" --read-only --tmpfs /tmp \
  --cap-drop ALL --security-opt no-new-privileges "$1" --mode json \
  --system-prompt 'Always call the read tool for file requests. Never guess the contents.' -p 'Read /etc/hostname' |
  jq -se --arg host "$hostname" '
    ( .[] | select(.type == "message_end" and .message.role == "assistant") |
      {stop: .message.stopReason, error: .message.errorMessage} ),
    any(.[]; .type == "tool_execution_end" and .toolName == "read"
    and .isError == false and .result.content[0].text == ($host + "\n"))'
