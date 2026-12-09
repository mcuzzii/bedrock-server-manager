# Minecraft Bedrock Server Provisioner

A shell-based interface for provisioning and managing Minecraft Bedrock servers using Docker Compose, Endstone, Waterdog, and Playit.

The provisioner uses a POSIX-compatible shell script (`server.sh`) allowing the same commands to work across macOS, Linux, and Windows environments with a compatible shell.

## Requirements

- Docker Engine or Docker Desktop
- Docker Compose V2 (`docker compose`)
- A POSIX-compatible shell:
  - **macOS:** Built-in `sh`
  - **Linux:** `sh`
  - **Windows:** Git Bash or WSL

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

## Server Setup Guide

Begin the creation of a Playit agent on the [Playit website](https://playit.gg) by choosing the Docker setup when prompted on the agent wizard. Give the agent any name, create the agent, and copy the secret key on the displayed Docker command. Run the following command with the given `playit-secret-key`:

```sh
TOKEN=<playit-secret-key> sh server.sh setup-playit
```

This agent provisions and manages the respective tunnels needed to publish the servers' addresses (one tunnel per server). A single agent can manage multiple tunnels, so only one Playit agent needs to be created even for setting up multiple servers.

To set up a server, create a tunnel under the same Playit agent hosting a Minecraft Bedrock server with WaterdogPE. Choose a `server-name` to refer to this server throughout the following instructions.
1. On the tunnel setup wizard, choose the Playit agent created from the previous instructions to host the tunnel.
2. Choose the Minecraft Bedrock server option indicating support for WaterdogPE.
3. Give the tunnel any name.
4. Configure how Playit reaches the server by changing the computer address field from `127.0.0.1` to `server-name`. Keep the default port (`19132`).
5. Choose any available routing location (global anycast for free Playit users).
6. Once created, open the Origin Configuration tab on the tunnel dashboard, copy the given NetherNet token (`nethernet-token`), and run the following command:

```sh
NAME=<server-name> TOKEN=<nethernet-token> sh server.sh create-server
```

This creates the Minecraft server with the default settings and connects it to the tunnel. On Minecraft Bedrock, join the server through the displayed IP address and port on the Playit tunnel dashboard. On devices where users play on the server, it may be necessary to add DNS servers `1.1.1.1` and `8.8.8.8` on the current Wi-Fi connection to prevent in-app `invalid server address` errors. On a personal hotspot or cellular data connection, this may be necessary as well, so the users might need to install an app that configures a VPN profile with the DNS servers.

Use the same `server-name` to refer to this server for all other commands. To create the server with different settings, refer to the Configuration section below.

## Commands

### `setup-playit`

Configures the Playit service using a provided secret key.

```sh
TOKEN=<playit-secret-key> sh server.sh setup-playit
```

### `create-server`

Creates and provisions a new Minecraft Bedrock server.

```sh
NAME=<server-name> TOKEN=<nethernet-token> sh server.sh create-server
```

This command:

1. Validates the required environment variables.
2. Runs the server creation tool with the supplied configuration.
3. Validates the generated Docker Compose configuration.
4. Starts the Endstone service.
5. Runs the server preparation service.
6. Recreates the Endstone service to install the Xuidforward plugin.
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

### `export-world`

Exports the server world into `/exports/<server-name>` as a compressed `.mcworld` file ready for import as a single player world.

```sh
NAME=<server-name> sh server.sh export-world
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
| `PLAYER_IDLE_TIMEOUT` | `0` | Player idle timeout in minutes |
| `DEFAULT_PLAYER_PERMISSION_LEVEL` | `member` | Default player permission level |
| `TEXTUREPACK_REQUIRED` | `false` | Require players to use the server texture pack |
| `CONTENT_LOG_FILE_ENABLED` | `false` | Enable content logging |
| `MAX_THREADS` | `0` | Maximum number of server threads |
| `LEVEL_SEED` | Empty | World generation seed |

Environment variables can be supplied inline when invoking the script:

```sh
NAME=<server-name> \
TOKEN=<nethernet-token> \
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

## Notes

- The provisioner requires Docker Compose V2, invoked as `docker compose`.
- Environment variables supplied inline apply to that command invocation only.
- `start` and `stop` operate on the entire Compose project.
- `start-server` and `stop-server` operate on the specified server's associated services.
- The `create-server` command requires both `NAME` and `TOKEN`.