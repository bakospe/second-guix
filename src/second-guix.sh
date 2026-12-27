#!/usr/bin/env bash

set -xe
if [ -z "$SECOND_GUIX_STATE_DIR" ]; then
    echo "second-guix.sh: SECOND_GUIX_STATE_DIR must be set"
    exit 1
fi
SECOND_GUIX_STATE_DIR=$(realpath -m "$SECOND_GUIX_STATE_DIR")
if [ "$SECOND_GUIX_FORCE_REBUILD" = "1" ] || ! docker image inspect second-guix; then
    docker build -t second-guix $(dirname "$(realpath "$0")")
fi
docker run \
    -it \
    -v "$SECOND_GUIX_STATE_DIR/gnu/store:/gnu/store" \
    -v "$SECOND_GUIX_STATE_DIR/var/guix:/var/guix" \
    -v "$SECOND_GUIX_STATE_DIR/var/log/guix:/var/log/guix" \
    -v "$HOME/.cache/second-guix:/root/.cache/guix" \
    -v "$HOME/.config/second-guix:/root/.config/guix" \
    -v "$HOME/.config/guix/channels.scm:/root/.config/guix/channels.scm:ro" \
    -v /etc/hosts:/etc/hosts:ro \
    --rm \
    second-guix \
    /bin/bash main.sh "$@"

