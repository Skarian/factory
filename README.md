# Factory

On Debian 12 x86-64, verify the release checksum for `factory-linux-x64.tar.gz`,
extract it under `/opt/pi` and run `PATH=/opt/pi/bin:$PATH pi` as a regular user.
Configure your own model provider. The disposable Ollama settings stay in Docker.

The first workload runs Pi as a non-root user against a disposable Ollama
server. Build and test with Docker and Bash on Linux.

    docker build -t factory .
    bash smoke.sh factory

For a VM that loses internet access, create a Docker volume with
`cache=$(docker volume create)` and run `bash smoke.sh --prepare "$cache"`.
After the firewall is active, run `bash smoke.sh factory "$cache"` on the
same VM, then `docker volume rm "$cache"`. The second run skips the model pull.

The test calls Pi's read tool offline and checks the exact container hostname.
It then runs the Pi CLI on an internal network with Qwen 2.5 0.5B and requires
a nonempty reply. Both runs use read-only containers without host mounts or
credentials. This tests the tool and inference separately. Autonomous tool
selection, coding quality and isolation from a real lab remain untested.

On main, CI publishes the tested image and its SHA-256 checksum. Pin the
archive digest in Home Lab before loading it. The model is separate and
the test uses a mutable model tag. Keep this trial off shared model servers.
