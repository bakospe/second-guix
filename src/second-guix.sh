#!/usr/bin/env bash

set -e
if [ -z "$SECOND_GUIX_STATE_DIR" ]; then
    echo "second-guix: SECOND_GUIX_STATE_DIR must be set" >&2
    exit 1
fi
SECOND_GUIX_STATE_DIR=$(realpath -m "$SECOND_GUIX_STATE_DIR")
if [ "$SECOND_GUIX_FORCE_REBUILD" = "1" ] || ! docker image inspect second-guix >/dev/null 2>&1; then
    docker build -t second-guix $(dirname "$(realpath "$0")")
fi
eval "$SECOND_GUIX_DOCKER_EXTRA_ARGS"
docker run \
    "${DOCKER_EXTRA_ARGS[@]}" \
    -v "$SECOND_GUIX_STATE_DIR/gnu/store:/gnu/store" \
    -v "$SECOND_GUIX_STATE_DIR/var/guix:/var/guix" \
    -v "$SECOND_GUIX_STATE_DIR/var/log/guix:/var/log/guix" \
    -v "$HOME/.cache/second-guix:/root/.cache/guix" \
    -v "$HOME/.config/second-guix:/root/.config/guix" \
    -v "$HOME/.config/guix/channels.scm:/root/.config/guix/channels.scm:ro" \
    -v /etc/hosts:/etc/hosts:ro \
    --cap-add=SYS_ADMIN \
    --cap-add=NET_ADMIN \
    --security-opt seccomp=unconfined \
    --rm \
    second-guix \
    /bin/bash /app/main.sh "$@"

