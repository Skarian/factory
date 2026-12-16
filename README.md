# Factory

The first workload runs Pi as a non-root user against a disposable Ollama
server. Build and test with Docker, Bash and jq on Linux.

    docker build -t factory .
    bash smoke.sh factory

The test uses Qwen 2.5 0.5B with a 4096-token context and temperature zero.
It disconnects Ollama from the default network before starting Pi.
Pi gets a read-only container, temporary scratch space, the read tool
and an internal network with the model. No host folders or credentials
are mounted. The test checks the actual tool result, since a small model can
misquote it. It does not test coding quality or isolation from a real lab.

On main, CI publishes the tested image and its SHA-256 checksum. Pin the
archive digest in Home Lab before loading it. The model is separate and
the test uses a mutable model tag. Keep this trial off shared model servers.
