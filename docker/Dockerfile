FROM rust:1.94.0-bookworm AS nanoda
RUN --mount=type=tmpfs,target=/build cd /build \
    && git init -q && git fetch --depth=1 https://github.com/ammkrn/nanoda_lib 90b9055e25a4e4a3fd0ad324649af8576dfa5754 \
    && git checkout --detach FETCH_HEAD && cargo build --release --locked -j 2 \
    && install target/release/nanoda_bin /usr/local/bin/nanoda_bin

FROM debian:bookworm-slim

RUN --mount=type=tmpfs,target=/var/lib/apt/lists apt-get update \
    && apt-get install -y --no-install-recommends build-essential ca-certificates curl git python3 \
    && groupadd --gid 10001 golf \
    && useradd --uid 10001 --gid 10001 --create-home golf \
    && install -d -o golf -g golf /opt/elan /opt/lean-golf /work

ENV ELAN_HOME=/opt/elan
ENV PATH=/opt/elan/bin:$PATH
USER golf
WORKDIR /opt/lean-golf

COPY --chown=golf:golf lean-toolchain lakefile.toml lake-manifest.json ./
RUN --mount=type=tmpfs,target=/tmp curl --fail --silent --show-error --location \
      https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh \
      --output /tmp/elan-init.sh \
    && sh /tmp/elan-init.sh -y --no-modify-path --default-toolchain none \
    && elan toolchain install "$(cat lean-toolchain)"

COPY --from=nanoda /usr/local/bin/nanoda_bin /usr/local/bin/
# Build the v4.33 exporter with the exact toolchain used for the proof.
RUN --mount=type=tmpfs,target=/tmp \
    export ELAN_TOOLCHAIN="$(cat lean-toolchain)" && cd /tmp && mkdir exporter && cd exporter \
    && git init -q && git fetch --depth=1 https://github.com/leanprover/lean4export 15f6055e299ad5b89345e533cc2192f4cc00f659 \
    && git checkout --detach FETCH_HEAD && lake build lean4export \
    && install .lake/build/bin/lean4export /opt/elan/bin/lean4export

RUN --mount=type=cache,target=/home/golf/.cache/mathlib,uid=10001,gid=10001 \
    lake exe cache get

COPY --chown=golf:golf . ./
RUN lake build && lake build golfcheck
