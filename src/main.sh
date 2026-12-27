set -xe
guix-daemon \
    --no-offload \
    --allow-aslr \
    --disable-chroot \
    --build-users-group=guixbuild \
    &
DAEMON_PID=$!
cleanup() {
    kill $DAEMON_PID || true
    wait $DAEMON_PID || true
}
trap cleanup EXIT INT TERM HUP
READY=0
ATTEMPT=0
while [ $ATTEMPT -lt 60 ]; do
    if guix gc --list-failures; then
        READY=1
        break
    fi
    kill -0 $DAEMON_PID
    sleep 1
    ATTEMPT=$((ATTEMPT + 1))
done
[ "$READY" = 1 ]
guix "$@"

