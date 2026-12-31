# Every ArtCraft app that has an MCP server, in one image, pinned to the versions listed below.
#
#   docker build -t artcraft-mcp .
#
# The first build can take hours. If it stops, run the same command again: finished apps are kept.
# If Docker runs out of memory, limit the parallel work:
#   docker build --build-arg JOBS=4 -t artcraft-mcp .
#
# Not included, because they have no MCP server: ArtCraft (the main app) and FontCraft.

FROM rust:1.100-trixie AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
      clang cmake nasm pkg-config libasound2-dev libdbus-1-dev libfontconfig1-dev \
 && rm -rf /var/lib/apt/lists/*
ARG JOBS=
ENV CARGO_PROFILE_RELEASE_LTO=off CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16 CARGO_PROFILE_RELEASE_DEBUG=0 CARGO_PROFILE_RELEASE_STRIP=symbols

# craft-build REPO COMMIT PACKAGE...   fetches one app, builds it and keeps its programs in /out
COPY --chmod=755 <<'SH' /usr/local/bin/craft-build
#!/bin/sh
set -eu
repo=$1; commit=$2; shift 2
export CARGO_TARGET_DIR=/target RUSTUP_TOOLCHAIN="$(rustup default | cut -d' ' -f1)"
[ -z "${JOBS:-}" ] || export CARGO_BUILD_JOBS="$JOBS"
git init -q /src && cd /src
git fetch -q --depth 1 "https://github.com/storytold/$repo" "$commit"
git checkout -q FETCH_HEAD
mkdir -p /out
for package in "$@"; do
  program=$package
  [ "$package" != artcraft-launcher-mcp ] || program=craft-ai-mcp
  cargo build --release --locked -p "$package"
  install -m 755 "/target/release/$program" "/out/$program"
done
cd / && rm -rf /src
SH

# Images, layout and documents
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build photocraft     a12f180f6231e37ee6e22123535099bbfea377a9 photocraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build lightcraft     a77279f99626d9afb675e05f00207fb36c49caf5 lightcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build vectorcraft    903a6fa8031004a6694f47f38a611c07218470fa vectorcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build designcraft    aa3b8c146caf56966b5999a1df7563b81a8509a3 designcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build wordcraft      e9eecb18a2bb6430f630fa8cd52a4695115437cc wordcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build deckcraft      58a253339dbb5ad9c139fe463c035209ef5b14ba deckcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build gridcraft      d9eafe113e208b201d84011b4f2a1b250763a7cf gridcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build pdfcraft       5843caa8a9765ba3363d234b06f5d277772b8e27 pdfcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build figcraft       d638eafe56339d7a38279635afb3f3821a433608 figcraft-cli figcraft-server

# 3D, video, animation and sound
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build cadcraft       c94f88c6ad9118feff9dea606e4a223eeb3fc479 cadcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build materialcraft  90845e4bcf67697fbc64daf4b9dc8d2371373ee8 materialcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build texturecraft   b7ce09a0476635466e057dc75b9cc1540ddce437 texturecraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build effectcraft    e04ffd4da62b43ec84908b4e5fe0b8a63561d4d3 effectcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build filmcraft      f34bf1353227a3108e7b9b11c1f3b1b417a82166 filmcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build anicraft       113800a41a59187ff685502ee15a290688f81b58 anicraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build loopcraft      fdfc86cea8ab28b3d845f26fa2805fe51002e1e1 loopcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build soundcraft     b3aa6a4f9cc034a5ee7206e1e3aa4b7cdfe9605e soundcraft-cli

# Cutting machines, software inspection, and the gateway that connects them all
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build stencilcraft   14c19f6f9130fd2c1fd5d46ff1b11d7eb0155481 stencilcraft-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build craft-anything fa670de076be94b472661e4182478af18f7c7237 craft-anything-cli
RUN --mount=type=cache,target=/target --mount=type=cache,target=/usr/local/cargo/registry --mount=type=cache,target=/usr/local/cargo/git \
    craft-build craft-launcher 8a049801e3e04e50adf9873fbb129af039a6c3ad artcraft-launcher-mcp

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libasound2t64 libdbus-1-3 libfontconfig1 \
 && rm -rf /var/lib/apt/lists/*
COPY --from=build /out/ /usr/local/bin/
# The list of apps the gateway offers. Delete a line here to leave an app out.
COPY apps.json /etc/artcraft/apps.json
ENV CRAFT_MCP_DIR=/etc/artcraft MATERIALCRAFT_CLI=/usr/local/bin/materialcraft-cli PHOTOCRAFT_CLI=/usr/local/bin/photocraft-cli
WORKDIR /work
CMD ["craft-ai-mcp", "--stdio"]
