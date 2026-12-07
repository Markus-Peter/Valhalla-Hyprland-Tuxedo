# Valhalla Hyprland (TUXEDO) – Fedora Atomic + Hyprland + Omarchy's desktop shell
ARG FEDORA_VERSION=45

# Build context: the repo, mounted into the build steps (not copied into the image)
FROM scratch AS ctx
COPY . /

# --- Stage 1: titlebar plugin, compiled against the COPR Hyprland ------------
FROM quay.io/fedora/fedora:${FEDORA_VERSION} AS titlebars
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=tmpfs,dst=/tmp \
    bash /ctx/build_files/build-titlebars.sh

# --- Stage 2: Quickshell exactly as Omarchy builds it (commit + patches) ----
FROM quay.io/fedora/fedora:${FEDORA_VERSION} AS quickshell
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=tmpfs,dst=/tmp \
    bash /ctx/build_files/build-quickshell.sh

# --- Stage 3: Omarchy's screensaver (Rust), with Valhalla's art -----------
FROM quay.io/fedora/fedora:${FEDORA_VERSION} AS screensaver
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=tmpfs,dst=/tmp \
    bash /ctx/build_files/build-screensaver.sh

# --- Stage 4: the OS image ---------------------------------------------------
# Fedora Sway Atomic is used only as a ready-made Wayland base (SDDM, PipeWire,
# NetworkManager, portals, fonts). The desktop you log into is Hyprland.
FROM quay.io/fedora-ostree-desktops/sway-atomic:${FEDORA_VERSION}

ARG FEDORA_VERSION
LABEL org.opencontainers.image.title="valhalla-hyprland-tuxedo" \
      org.opencontainers.image.description="Fedora Atomic + Hyprland with Omarchy's desktop, TUXEDO drivers + TCC" \
      org.opencontainers.image.source="https://github.com/Markus-Peter/Valhalla-Hyprland-Tuxedo" \
      containers.bootc="1"

ARG IMAGE_NAME=valhalla-hyprland-tuxedo
ARG IMAGE_VENDOR=markus-peter

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=bind,from=titlebars,source=/out,target=/titlebars \
    --mount=type=bind,from=quickshell,source=/out,target=/quickshell \
    --mount=type=bind,from=screensaver,source=/out,target=/screensaver \
    --mount=type=cache,dst=/var/cache/libdnf5 \
    --mount=type=tmpfs,dst=/tmp \
    --mount=type=secret,id=GITHUB_TOKEN \
    IMAGE_NAME="${IMAGE_NAME}" IMAGE_VENDOR="${IMAGE_VENDOR}" \
    /ctx/build_files/build.sh

RUN bootc container lint
