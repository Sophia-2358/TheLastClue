# The Last Clue — Coding Rules

These rules apply to every script generated or modified in this project. Follow them without exception unless the user explicitly overrides a rule for a specific case.

---

## 1. Code Organization

### One responsibility per file
Each script does one thing. A module that generates cases does not also handle UI. A service that manages player data does not also validate accusations.

### File placement
| Code type | Location |
|---|---|
| Player input, UI logic | `src/client/Controllers/` |
| UI components and screens | `src/client/UI/` |
| Server-side game systems | `src/server/Services/` |
| Game constants and settings | `src/shared/Config/` |
| Shared logic and algorithms | `src/shared/Modules/` |
| Type definitions | `src/shared/Types/` |
| Unit tests | `tests/` |

### Require at the top
All `require()` calls go at the top of the file, before any logic.

```luau
-- Correct
local CaseGenerator = require(script.Parent.CaseGenerator)
local Types = require(game.ReplicatedStorage.Shared.Types)

local function generateCase()
    -- ...
end
```

Never require inside a function unless there is a documented circular dependency reason.

---

## 2. Naming Conventions

| Item | Convention | Example |
|---|---|---|
| Files and modules | PascalCase | `CaseGenerator`, `DeductionSolver` |
| Functions | camelCase | `generateCase()`, `validateSolution()` |
| Variables | camelCase | `currentCase`, `suspectList` |
| Constants | SCREAMING_SNAKE_CASE | `MAX_SUSPECTS`, `DEFAULT_TIME_LIMIT` |
| Types | PascalCase | `Suspect`, `Case`, `Clue` |
| RemoteEvents | PascalCase with descriptive name | `AccusationSubmitted`, `CaseStarted` |
| Folders | PascalCase | `Controllers`, `Services`, `Modules` |

### Be descriptive
Variable and function names must describe what they contain or do.

```luau
-- Wrong
local x = getSuspects()
local function run()

-- Correct
local suspectList = getSuspects()
local function startInvestigationPhase()
```

---

## 3. Security Rules

### The server owns the solution
The correct solution (culprit, weapon, location) is generated and stored only on the server. It is never sent to the client under any circumstances.

### Server validates all answers
When a player submits an accusation, the client sends the player's guess to the server. The server compares it to the solution and returns only the result (correct or incorrect). The client never performs this comparison itself.

### Clue distribution is server-controlled
In cooperative mode, the server decides which clues each player receives. The client only displays what the server sends. A client cannot request clues it was not assigned.

### Never trust client input
All data sent from the client to the server must be validated before use. Check that values are the correct type, within expected ranges, and refer to entities that actually exist in the current case.

```luau
-- Server-side validation example
local function onAccusationSubmitted(player, guess)
    if typeof(guess) ~= "table" then return end
    if typeof(guess.suspectId) ~= "string" then return end
    if typeof(guess.weaponId) ~= "string" then return end
    if typeof(guess.locationId) ~= "string" then return end
    -- proceed with validation
end
```

### No sensitive data in ReplicatedStorage
ReplicatedStorage is visible to all clients. Never store solutions, answer keys, or server-side logic results there.

---

## 4. Type Annotations

All functions and data structures in `src/shared` must have type annotations. Server and client scripts should annotate types wherever the data structure is non-trivial.

```luau
-- Type definitions go in src/shared/Types/
export type Suspect = {
    id: string,
    name: string,
    description: string,
    isAlive: boolean,
}

export type Solution = {
    suspectId: string,
    weaponId: string,
    locationId: string,
}

export type Clue = {
    id: string,
    text: string,
    revealsAbout: "suspect" | "weapon" | "location",
}

export type Case = {
    id: string,
    title: string,
    suspects: { Suspect },
    weapons: { string },
    locations: { string },
    clues: { Clue },
    timeLimitSeconds: number?,
}
```

The solution is not included in the Case type sent to clients. It exists only in a separate server-side structure.

---

## 5. Error Handling

### Never let errors crash silently
Use `pcall` for operations that can fail (DataStore, external data, case generation).

```luau
local success, result = pcall(function()
    return DataStore:GetAsync(key)
end)

if not success then
    warn("DataStore read failed for key: " .. key .. " | Error: " .. tostring(result))
    return nil
end
```

### Use warn() for non-fatal issues
Use `warn()` when something unexpected happens but the game can continue. Use `error()` only when the system cannot recover.

### Log context with errors
When logging an error, include enough context to identify what failed and why.

```luau
-- Wrong
warn("Something went wrong")

-- Correct
warn("CaseGenerator: failed to validate case " .. caseId .. " — no unique solution found")
```

---

## 6. The Case Generation Rule

This rule is mandatory and must never be broken:

1. **Generate the solution first** (culprit, weapon, location)
2. **Derive all clues from that solution**
3. **Validate that exactly one solution is possible**
4. **Only then mark the case as ready**

Do not generate clues independently and then try to find a matching solution. Always start with the answer.

---

## 7. No Unnecessary Code

### No dead code
Do not leave commented-out code blocks in committed files. If a feature is incomplete, use a clear `-- TODO:` comment explaining what is missing.

```luau
-- TODO: implement hint cooldown system (Phase 10)
```

### No duplicate logic
If the same logic is needed in more than one place, extract it into a shared module. Do not copy-paste functions between scripts.

### No premature features
Do not implement features that are not in the current phase. Build only what is needed now. Future phases will add their own systems.

---

## 8. Testing Requirements

Every module in `src/shared/Modules/` must have a corresponding test file in `tests/`.

Each test file must cover:
- Normal expected behavior
- Edge cases (empty inputs, minimum and maximum values)
- Invalid inputs (wrong types, missing fields)

Tests must be runnable independently without requiring a live Roblox session where possible.

---

## 9. RemoteEvent and RemoteFunction Naming

Name remote events and functions by the action that triggered them, not by the system that handles them.

```luau
-- Wrong
RequestServer
ClientToServer

-- Correct
AccusationSubmitted
HintRequested
CaseStarted
CompanionDied
```

Remote events and functions are defined and stored on the server. Clients reference them by path, not by creating their own.

---

## 10. Comments

Write comments that explain **why**, not **what**. The code itself shows what is happening. The comment explains the reasoning behind a decision.

```luau
-- Wrong
-- Loop through suspects
for _, suspect in ipairs(suspects) do

-- Correct
-- Exclude the victim from the suspect list — they cannot be their own murderer
for _, suspect in ipairs(suspects) do
    if suspect.id == victimId then continue end
```

Each module must begin with a brief header comment describing its responsibility.

```luau
-- CaseGenerator
-- Generates a new mystery case with a unique solution.
-- Always call validate() after generate() before marking a case as ready.
```
