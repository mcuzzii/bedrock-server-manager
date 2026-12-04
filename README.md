# Minecraft Bedrock Server Provisioner

A shell-based interface for provisioning and managing Minecraft Bedrock servers using Docker Compose, Endstone, Waterdog, and Playit.

The provisioner uses a POSIX-compatible shell script (`server.sh`) instead of Make, allowing the same commands to work across macOS, Linux, and Windows environments with a compatible shell.

## Requirements

- Docker Engine or Docker Desktop
- Docker Compose V2 (`docker compose`)
- A POSIX-compatible shell:
  - **macOS:** Built-in `sh`
  - **Linux:** `sh`
  - **Windows:** Git Bash or WSL
- A valid Playit secret key when provisioning or configuring Playit

## Usage

Run the provisioner from its directory:

```sh
sh server.sh <command>
```

The script automatically changes to its own directory, so it can also be invoked using an absolute or relative path from another working directory.

To display available commands:

```sh
sh server.sh
```

## Commands

### `setup-playit`

Configures the Playit service using a provided secret key.

```sh
TOKEN=<playit-secret-key> sh server.sh setup-playit
```

### `create-server`

Creates and provisions a new Minecraft Bedrock server.

```sh
NAME=<server-name> TOKEN=<playit-secret-key> sh server.sh create-server
```

This command:

1. Validates the required environment variables.
2. Runs the server creation tool with the supplied configuration.
3. Validates the generated Docker Compose configuration.
4. Starts the Endstone service.
5. Runs the server preparation service.
6. Recreates the Endstone service.
7. Starts the corresponding Playit and Waterdog services.
8. Displays the resulting service status.

### `start`

Starts all services defined in the Docker Compose configuration.

```sh
sh server.sh start
```

Equivalent to:

```sh
docker compose up -d
```

### `stop`

Stops all running services defined in the Docker Compose configuration.

```sh
sh server.sh stop
```

Equivalent to:

```sh
docker compose stop
```

### `start-server`

Starts the Playit and Waterdog services associated with a specific server.

```sh
NAME=<server-name> sh server.sh start-server
```

### `stop-server`

Stops the Waterdog and Bedrock services associated with a specific server.

```sh
NAME=<server-name> sh server.sh stop-server
```

## Configuration

The `create-server` command supports the following environment variables.

| Variable | Default | Description |
|---|---|---|
| `DIFFICULTY` | `normal` | Server difficulty |
| `GAMEMODE` | `survival` | Default game mode |
| `FORCE_GAMEMODE` | `false` | Force players into the configured game mode |
| `MAX_PLAYERS` | `20` | Maximum number of players |
| `VIEW_DISTANCE` | `32` | Maximum view distance |
| `TICK_DISTANCE` | `4` | Simulation distance |
| `ALLOW_CHEATS` | `false` | Enable cheats |
| `ALLOW_LIST` | `false` | Enable the player allowlist |
| `PLAYER_IDLE_TIMEOUT` | `30` | Player idle timeout in minutes |
| `DEFAULT_PLAYER_PERMISSION_LEVEL` | `member` | Default player permission level |
| `TEXTUREPACK_REQUIRED` | `false` | Require players to use the server texture pack |
| `CONTENT_LOG_FILE_ENABLED` | `false` | Enable content logging |
| `MAX_THREADS` | `0` | Maximum number of server threads |
| `LEVEL_SEED` | Empty | World generation seed |

Environment variables can be supplied inline when invoking the script:

```sh
NAME=reicuzzy-smp \
TOKEN=<playit-secret-key> \
DIFFICULTY=hard \
GAMEMODE=survival \
MAX_PLAYERS=30 \
sh server.sh create-server
```

Variables not explicitly provided use their default values.

## Platform Compatibility

The script uses POSIX shell syntax and does not require GNU Make, Bash-specific features, or platform-specific command interpreters.

| Platform | Supported invocation |
|---|---|
| macOS | `sh server.sh <command>` |
| Linux | `sh server.sh <command>` |
| Windows (Git Bash) | `sh server.sh <command>` |
| Windows (WSL) | `sh server.sh <command>` |

On Windows, Docker CLI and Docker Compose must be accessible from the shell being used.

### Line endings

To maintain compatibility across operating systems, configure Git to preserve LF line endings for shell scripts.

Add the following to `.gitattributes`:

```gitattributes
*.sh text eol=lf
```

## Notes

- The provisioner requires Docker Compose V2, invoked as `docker compose`.
- Environment variables supplied inline apply to that command invocation only.
- `start` and `stop` operate on the entire Compose project.
- `start-server` and `stop-server` operate on the specified server's associated services.
- The `create-server` command requires both `NAME` and `TOKEN`.
- Keep Playit secret keys out of version control. Store persistent secrets in an appropriately protected `.env` file where supported by your Compose configuration.