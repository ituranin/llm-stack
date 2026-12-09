# Gufo + Qwen4 + Hermes Agent (Docker)

This setup is for a Strix Halo PC with shared memory. It runs Gufo/Qwen4 on the AMD Radeon GPU and connects Hermes Agent to Gufo over a user-defined Docker network. Hermes projects persist on the host in `/mnt/SSDDATA/hermes-workspace` and are mounted inside the container at `/workspace`. The scripts in this repo are generated. Change volume pathes as you like.

## Files and persistence

- Docker volume `/mnt/SSDDATA/gufo-models`: downloaded Qwen4 model files.
- `/mnt/SSDDATA/hermes` -> `/opt/data`: Hermes configuration, credentials, sessions and agent state.
- `/mnt/SSDDATA/hermes-workspace` -> `/workspace`: coding projects and files created by Hermes.

## Requirements

- Linux host with Docker Engine and AMD GPU device nodes `/dev/kfd` and `/dev/dri`.
- Host GPU drivers/runtime configured for the Gufo runtime image.
- `getent` and `video`/`render` groups available on the host.

in `/etc/default/grub` set `GRUB_CMDLINE_LINUX_DEFAULT="quiet splash ttm.pages_limit=12582912 ttm.page_pool_size=12582912"` and run `update-grub`. This is for 48GB shared memory gpu allocation. I have 64GB total.

## First-time setup

Make scripts executable:

```bash
chmod +x *.sh
```

Download the model:

```bash
./download-model.sh
```

Start Gufo:

```bash
./serve-model.sh
```

Check readiness from the host:

```bash
curl http://127.0.0.1:8080/ready
curl http://127.0.0.1:8080/v1/models
```

Configure Hermes:

```bash
./setup-hermes.sh
```

In the Hermes model wizard choose Custom endpoint and use:

- Base URL: `http://gufo:8080/v1`
- API key: `local` (Gufo ignores API keys; placeholder only)
- Model: `qwen4-35b-a3b-q4`
- Context length: `262144`, matching Gufo's `GUFO_CONTEXT`/`--context`

Complete Telegram setup when prompted. Keep the bot token private and restrict access with your Telegram user ID allowlist.

Start the gateway:

```bash
./start-hermes.sh
```

## Useful commands

```bash
docker logs -f hermes-agent
docker start hermes-agent
./stop-hermes.sh
```

To remove and recreate only the Hermes container (not its data):

```bash
docker rm -f hermes-agent
./start-hermes.sh
```

Hermes runs with uid and gid 10000 so you need to make sure the volumes are in the same group and have group permissions.
Your local user must also be in the group to access the files from host:

```bash
sudo groupadd -g 10000 hermes
sudo usermod -aG hermes "$USER"
sudo chown -R :hermes /mnt/SSDDATA/hermes
sudo chown -R :hermes /mnt/SSDDATA/hermes-workspace
sudo chmod 750 /mnt/SSDDATA/hermes
sudo chmod 750 /mnt/SSDDATA/hermes-workspace
newgrp hermes
```

## Workspace test

Ask Hermes to create `/workspace/hello-world/README.md`. It should appear on the host at `/mnt/SSDDATA/hermes-workspace/hello-world/README.md`.

The bind mount makes files persistent, but coding tools must still be configured/asked to work in `/workspace`. The `-w /workspace` setting makes it the container's default working directory; individual tools may have their own working-directory settings.

## Notes and security

- Keep Gufo running while Hermes uses the model.
- Gufo's API has no authentication. The host port is bound to `127.0.0.1` and the API is intended to remain on the private Docker network; do not publish it publicly.
- The XDNA2 NPU is not passed through: this configuration targets the Radeon GPU for Qwen inference.
- `262144` context consumes more memory than smaller contexts. If you change `GUFO_CONTEXT`, update Hermes `context_length` to match and verify the runtime supports the requested context on your hardware.
