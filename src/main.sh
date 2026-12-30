set -e
guix-daemon \
    --no-offload \
    --allow-aslr \
    --build-users-group=guixbuild \
    >/dev/null 2>&1 &
DAEMON_PID=$!
cleanup() {
    kill $DAEMON_PID $GUIX_PID >/dev/null 2>&1 || true
    wait $DAEMON_PID >/dev/null 2>&1 || true
}
trap cleanup EXIT INT TERM HUP
READY=0
ATTEMPT=0
while [ $ATTEMPT -lt 60 ]; do
    if guix gc --list-failures >/dev/null 2>&1; then
        READY=1
        break
    fi
    kill -0 $DAEMON_PID
    sleep 1
    ATTEMPT=$((ATTEMPT + 1))
done
[ "$READY" = 1 ]
guix "$@" &
GUIX_PID=$!
wait $GUIX_PID

