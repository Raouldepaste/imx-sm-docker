# imx-sm-docker

A ready-to-use Docker development environment for the [NXP i.MX System Manager](https://github.com/nxp-imx/imx-sm) firmware. You can:
1. [Pull the image from dockerhub](#pull-from-dockerhub)
1. [Clone this repo, build the image](#clone-repo-and-build-image)

And then attach VS Code to the container, and you have a full build + debug workflow and environment.

---

## Prerequisites

Install these on your **host** machine before doing anything else.

| Tool | Where to get it | Note|
|------|-----------------|-----|
| Git | https://git-scm.com/downloads |
| Docker Desktop (Windows / macOS) | https://www.docker.com/products/docker-desktop |
| Docker Engine (Linux) | https://docs.docker.com/engine/install/ |See [Engine in WSL](#engine-in-wsl) if Docker Desktop is not an option for you (mine didn't work on Windows)|
| Visual Studio Code | https://code.visualstudio.com/ |
| Docker Extension| `ms-azuretools.vscode-docker` | Manage containers, attach a VS Code window to a running container |
| Remote Development Extension| `ms-vscode-remote.vscode-remote-extensionpack` | Contains Dev Containers extention

---


## Pull from DockerHub

In a command line after docker is installed/in Docker Descktop:

1. `docker pull raouldepaste/imx-sm-dev:latest` or search for the image in docker descktop and pull it
1. Start a container from the image: `docker run --rm -d raouldepaste/imx-sm-dev:latest`
1. Continue from [Attaching VS Code to the Container](#attaching-vs-code-to-the-container) and don't forget to `git pull`inside the container once you have it up and running


---
## Clone repo and build image

```bash
# 1. Clone this repo
git clone https://github.com/<your-username>/imx-sm-docker.git
cd imx-sm-docker

# 2. Build the image and start the container in the background
docker compose up -d --build

Or directly from the "docker-compose.yml" file, at the top of the file will appear a "Run All Sevices" button
```

The build step clones the upstream `imx-sm` repository into the image and installs all required packages (`gcc`, `make`, `gdb`, `perl`, `srecord`, etc.). This takes a few minutes the first time.

---

## Attaching VS Code to the Container

1. Open VS Code on your host.
2. Open the **Containers** panel in the Activity Bar (container icon on the left).
3. Find `imx-sm-docker-imx-sm-dev-1` (or the name shown by `docker ps`).
4. Right-click the container → **Attach Visual Studio Code**.
5. A new VS Code window opens with the workspace already set to `/workspace/imx-sm`.
6. **Install the C/C++ Extension Pack inside the container.**

> **If the imx-sm folder doesn't open by default:** Open a folder like you would normaly in VS Code, the repo will be at /workspace/imx-sm/`

---

## Build & Run

All commands run **inside the container** (VS Code terminal or a `docker exec` shell).

```bash
# Generate config headers - run once after a fresh clone or after a config change
make config=simu cfg

# Build the simulation binary (output: build/simu/sm)
make config=simu all

# Run all tests
./build/simu/sm

# Debug with GDB
gdb ./build/simu/sm
```

### Using VS Code Build Tasks

Press `Ctrl+Shift+B` (default build task) or open the Command Palette → `Tasks: Run Task`.

| Task label | What it does |
|------------|-------------|
| `build-simu-tests` | `make config=simu T=all` — builds with the full unit-test suite (**default**) |
| `build-simu-single-test` | `make config=simu T=<name>` — prompts for a test group name, e.g. `scmi_clock` |
| `clean-simu` | `make config=simu clean` — removes the `build/simu/` directory |

---

## Debugging in VS Code

>**Press `F5` to start the default launch configuration.**

Two launch configurations are provided (`.vscode/launch.json`):

| Configuration | What it does |
|--------------|-------------|
| **Debug SM simu (all tests)** | Runs `build-simu-tests` task, then launches `build/simu/sm` under GDB. AddressSanitizer and UBSan are configured automatically. |
| **Attach to running SM simu** | Attaches GDB to an already-running `build/simu/sm` process. |




## Engine in WSL

In case Docker Desktop doesn't work for you(maybe you are on a company laptop), you have to install Docker Engine inside Ubuntu on WSL.

In a terminal, either open an existing Ubuntu distribution with `wsl -d Ubuntu` or install one with `wsl --install Ubuntu` and then open it. 

It will prompt you for a username and password, use whatever you want.

Once you are inside Ubuntu, you have to install Docker Engine on it by follwing: https://docs.docker.com/engine/install/ubuntu/

Once docker is installed, clone this repository inside the Ubuntu distribution( `git clone <repo-link>` in the wsl terminal). 

After the repo is cloned, `cd imx-sm-docker` and open it in VS Code with `code .` (The VS Code server might start installing the first time)

After that continuie from the docker compose part in the [Clone repo and build image](#clone-repo-and-build-image) section