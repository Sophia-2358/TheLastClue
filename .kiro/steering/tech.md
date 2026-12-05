# The Last Clue — Technical Document

## Overview

The Last Clue is built on Roblox using Luau, the scripting language of the Roblox platform. The project uses Rojo to synchronize local files written in Kiro IDE with Roblox Studio.

---

## Platform

- **Engine:** Roblox
- **Language:** Luau (a typed superset of Lua 5.1)
- **IDE:** Kiro IDE (local development)
- **Sync Tool:** Rojo 7.7.1
- **Toolchain Manager:** Rokit 1.2.0
- **Version Control:** Git

---

## Project Structure

```
TheLastClue/
│
├── .kiro/
│   └── steering/
│       ├── product.md       # Game concept and design
│       ├── tech.md          # This document
│       └── rules.md         # Coding rules
│
├── src/
│   ├── client/              # Code that runs on the player's device
│   │   ├── Controllers/     # Handle player input and client-side logic
│   │   └── UI/              # Menus, notebook, deduction grid
│   │
│   ├── server/              # Code that runs on the Roblox server
│   │   └── Services/        # Game systems (case management, validation, data)
│   │
│   └── shared/              # Code accessible by both client and server
│       ├── Config/          # Game settings and constants
│       ├── Modules/         # Shared game logic (deduction engine, case generator)
│       └── Types/           # Data structures and type definitions
│
├── tests/                   # Unit tests for shared modules
│
├── default.project.json     # Rojo project configuration
└── rokit.toml               # Rokit tool definitions
```

---

## Rojo Synchronization

Rojo maps local folders to Roblox services:

| Local Path     | Roblox Location                              |
|----------------|----------------------------------------------|
| `src/shared`   | `ReplicatedStorage.Shared`                   |
| `src/server`   | `ServerScriptService.Server`                 |
| `src/client`   | `StarterPlayer.StarterPlayerScripts.Client`  |

To start syncing:
```
rojo serve
```
Then connect via the Rojo plugin inside Roblox Studio.

---

## Client-Server Architecture

Roblox separates code into two environments:

### Server (`src/server`)
- Runs on Roblox's servers, not on the player's device
- Has authority over all game state
- Generates mystery cases and holds the correct solution
- Validates player accusations
- Manages NPC states and companion deaths
- Saves and loads player data via DataStore
- Communicates with clients using RemoteEvents and RemoteFunctions

### Client (`src/client`)
- Runs on each player's individual device
- Handles UI rendering and player input
- Displays clues, the deduction grid, and the investigation notebook
- Sends player actions (accusation submissions, clue requests) to the server
- Never holds the correct solution — always requests validation from the server

### Shared (`src/shared`)
- Accessible by both client and server
- Contains data structures, type definitions, game constants, and pure logic modules
- The deduction engine and case data structures live here
- No code in shared should depend on whether it is running on client or server

---

## Communication Between Client and Server

Roblox uses RemoteEvents and RemoteFunctions for client-server communication.

| Type | Direction | Use Case |
|---|---|---|
| RemoteEvent | Server → Client | Notify client of case start, NPC death, case result |
| RemoteEvent | Client → Server | Player submits accusation, requests a hint |
| RemoteFunction | Client → Server | Client requests data that requires a server response |

**Security rule:** The server never sends the solution to the client. The client only receives clues the player has legitimately discovered. All answer validation happens on the server.

---

## Data Persistence

Player data is saved using Roblox DataStore:

- Case completion history
- NPC companion states (alive or dead)
- Player progression and experience
- Unlocked cosmetics
- Leaderboard scores

DataStore is accessed only from server scripts. Clients never read or write DataStore directly.

---

## Mystery Case System

The case system follows this order every time a new case is generated:

1. **Generate the solution first** — culprit, weapon, and location are chosen
2. **Derive clues from the solution** — clues are based on the actual answer
3. **Validate the puzzle** — confirm that exactly one solution is logically possible
4. **Distribute clues to players** — in cooperative mode, clues are split between players

This order is mandatory. Clues are never generated independently of the solution.

---

## Type Safety

Luau supports optional type annotations. All shared data structures must be typed.

Example:
```luau
type Suspect = {
    id: string,
    name: string,
    isAlive: boolean,
}

type Case = {
    id: string,
    suspects: { Suspect },
    weapons: { string },
    locations: { string },
    solution: Solution,
    clues: { Clue },
}
```

---

## Module Pattern

All modules use the standard Luau module pattern:

```luau
local MyModule = {}

function MyModule.doSomething()
    -- logic here
end

return MyModule
```

Modules never use global variables. All dependencies are required at the top of the file.

---

## Testing

Tests are written in the `tests/` folder. Each test file corresponds to one module in `src/shared`.

Tests must cover:
- Case generation (valid structure)
- Solution generation (exactly one correct answer)
- Clue generation (clues correctly point to the solution)
- Deduction solver (correct elimination logic)
- Case validator (rejects ambiguous puzzles)
