# Factory

The first workload runs Pi as a non-root user against a disposable Ollama
server. Build and test with Docker and Bash on Linux.

    docker build -t factory .
    bash smoke.sh factory

The test calls Pi's read tool offline and checks the exact container hostname.
It then runs the Pi CLI on an internal network with Qwen 2.5 0.5B and requires
a nonempty reply. Both runs use read-only containers without host mounts or
credentials. This tests the tool and inference separately. Autonomous tool
selection, coding quality and isolation from a real lab remain untested.

On main, CI publishes the tested image and its SHA-256 checksum. Pin the
archive digest in Home Lab before loading it. The model is separate and
the test uses a mutable model tag. Keep this trial off shared model servers.
