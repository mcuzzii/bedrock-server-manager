#!/bin/sh
set -eu

# Resolve the directory containing this script.
SCRIPT_DIR=$(CDPATH= cd "$(dirname "$0")" && pwd -P)
cd "$SCRIPT_DIR"

# Configuration defaults (equivalent to Makefile ?=).
: "${DIFFICULTY=normal}"
: "${GAMEMODE=survival}"
: "${FORCE_GAMEMODE=false}"
: "${MAX_PLAYERS=20}"
: "${VIEW_DISTANCE=32}"
: "${TICK_DISTANCE=4}"
: "${ALLOW_CHEATS=false}"
: "${ALLOW_LIST=false}"
: "${PLAYER_IDLE_TIMEOUT=0}"
: "${DEFAULT_PLAYER_PERMISSION_LEVEL=member}"
: "${TEXTUREPACK_REQUIRED=false}"
: "${CONTENT_LOG_FILE_ENABLED=false}"
: "${MAX_THREADS=0}"
: "${LEVEL_SEED=}"

die() {
    printf 'ERROR: %s\n' "$1" >&2
    exit 1
}

require_name() {
    [ -n "${NAME:-}" ] || die "Specify NAME=<server-name>"
}

require_token() {
    [ -n "${TOKEN:-}" ] || die "Specify TOKEN=<secret-key>"
}

is_running() {
    require_name
    docker ps --format '{{.Names}}' | grep -q "^${NAME}$"
}

setup_playit() {
    require_token

    docker compose run --rm --no-deps \
        -e TOKEN="$TOKEN" \
        setup-playit-tool

    docker compose config --quiet
    docker compose up -d --force-recreate playit

    printf 'Playit agent configured and started.\n'
}

create_server() {
    require_name
    require_token

    printf 'Generating Compose services for %s...\n' "$NAME"

    docker compose run --rm --no-deps \
        -e SERVER_NAME="$NAME" \
        -e NETHERNET_TOKEN="$TOKEN" \
        -e LEVEL_NAME="$NAME-world" \
        -e DIFFICULTY="$DIFFICULTY" \
        -e GAMEMODE="$GAMEMODE" \
        -e FORCE_GAMEMODE="$FORCE_GAMEMODE" \
        -e MAX_PLAYERS="$MAX_PLAYERS" \
        -e VIEW_DISTANCE="$VIEW_DISTANCE" \
        -e TICK_DISTANCE="$TICK_DISTANCE" \
        -e ALLOW_CHEATS="$ALLOW_CHEATS" \
        -e ALLOW_LIST="$ALLOW_LIST" \
        -e PLAYER_IDLE_TIMEOUT="$PLAYER_IDLE_TIMEOUT" \
        -e DEFAULT_PLAYER_PERMISSION_LEVEL="$DEFAULT_PLAYER_PERMISSION_LEVEL" \
        -e TEXTUREPACK_REQUIRED="$TEXTUREPACK_REQUIRED" \
        -e CONTENT_LOG_FILE_ENABLED="$CONTENT_LOG_FILE_ENABLED" \
        -e MAX_THREADS="$MAX_THREADS" \
        -e LEVEL_SEED="$LEVEL_SEED" \
        create-server-tool

    printf 'Validating generated Compose configuration...\n'
    docker compose config --quiet

    printf 'Initializing Endstone...\n'
    docker compose up -d "$NAME"

    printf 'Installing Xuidforward...\n'
    docker compose up -d --force-recreate "$NAME-prep"

    printf 'Restarting Endstone to load Xuidforward...\n'
    docker compose up -d --no-deps --force-recreate "$NAME"

    printf 'Starting Playit and Waterdog...\n'
    docker compose up -d playit "$NAME-waterdog"

    printf '\n'
    printf 'Server %s has been provisioned.\n' "$NAME"
    printf 'Endstone: %s\n' "$NAME"
    printf 'Waterdog: %s\n' "$NAME-waterdog"
    printf 'Prep:     %s\n' "$NAME-prep"
}

start() {
    docker compose up -d
}

stop() {
    docker compose stop
}

start_server() {
    require_name
    if is_running; then
        echo "$NAME is already running."
        return 0
    fi
    docker compose up -d playit "$NAME-waterdog"
}

stop_server() {
    require_name
    if ! is_running; then
        echo "$NAME is not running."
        return 0
    fi
    docker compose stop "$NAME-waterdog" "$NAME"
}

export_world() {
    require_name
    if is_running; then
        echo "$NAME is still running. Server must be stopped first before exporting."
        return 0
    fi
    docker compose run --rm --no-deps \
        -e NAME="$NAME" \
        export-tool
}

usage() {
    cat <<'EOF'
Usage:
    sh server.sh <command>

Commands:
    setup-playit    Configure and start Playit
    create-server   Generate and provision a server
    start           Start all Compose services
    stop            Stop all Compose services
    start-server    Start Playit and a specific server's Waterdog
    stop-server     Stop a specific server and its Waterdog
    export          Exports the server's world into the exports folder

Configuration environment variables:
    NAME
    TOKEN
    DIFFICULTY
    GAMEMODE
    FORCE_GAMEMODE
    MAX_PLAYERS
    VIEW_DISTANCE
    TICK_DISTANCE
    ALLOW_CHEATS
    ALLOW_LIST
    PLAYER_IDLE_TIMEOUT
    DEFAULT_PLAYER_PERMISSION_LEVEL
    TEXTUREPACK_REQUIRED
    CONTENT_LOG_FILE_ENABLED
    MAX_THREADS
    LEVEL_SEED
EOF
}

case "${1:-}" in
    setup-playit)
        setup_playit
        ;;
    create-server)
        create_server
        ;;
    start)
        start
        ;;
    stop)
        stop
        ;;
    start-server)
        start_server
        ;;
    stop-server)
        stop_server
        ;;
    export-world)
        export_world
        ;;
    *)
        usage
        exit 1
        ;;
esac