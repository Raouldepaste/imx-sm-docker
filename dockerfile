FROM ubuntu:24.04

# Prevent apt from prompting for timezone / keyboard input
ENV DEBIAN_FRONTEND=noninteractive

# Placeholder for the ARM toolchain root (not needed for simu, but keeps
# the Makefile variable consistent if cross-compile is ever added)
ENV TOOLS=/opt/tools

# --------------------------------------------------------------------
# System packages
#
#   build-essential   -- gcc, g++, make, binutils
#   gcc-multilib      -- 32-bit headers/stubs (simu config uses -m32)
#   g++-multilib      -- 32-bit C++ support for address/undefined sanitizers
#   git               -- clone and pull the repo
#   perl              -- configtool.pl and build_info.mak both require it
#   srecord           -- provides srec_cat used by hex-generation targets
#   gdb               -- native debugger for the simu binary
#   python3           -- utilities / scripting
#   wget              -- download toolchain archives if needed later
# --------------------------------------------------------------------
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        gcc-multilib \
        g++-multilib \
        git \
        perl \
        srecord \
        gdb \
        python3 \
        wget \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Clone the imx-sm repository into the container image
RUN git clone https://github.com/nxp-imx/imx-sm.git /workspace/imx-sm

WORKDIR /workspace/imx-sm

COPY .vscode /workspace/imx-sm/.vscode

# Append custom gitignore entries if not already present, or create the file
RUN touch /workspace/imx-sm/.gitignore && \
    grep -qxF '.vscode/' /workspace/imx-sm/.gitignore || echo '.vscode/' >> /workspace/imx-sm/.gitignore && \
    grep -qxF 'build/'   /workspace/imx-sm/.gitignore || echo 'build/'   >> /workspace/imx-sm/.gitignore

# -----------------------------------------------------------------------
# Usage:
#
#   docker build -t imx-sm-dev .
#   docker run --rm -it imx-sm-dev
#
#   Inside the container:
#     git pull --rebase                     # update to latest
#     make config=simu cfg                  # generate config headers (once)
#     make config=simu all                  # compile
#     ./build/simu/sm                       # run
#     gdb ./build/simu/sm                   # debug
# -----------------------------------------------------------------------

# When run detached (-d) from the VS Code containers extension there is no
# TTY, so bash would exit immediately. sleep infinity keeps the container
# alive; open an interactive shell with: docker exec -it <name> bash
CMD ["sleep", "infinity"]
