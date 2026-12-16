# Round-Based Game Framework (Luau)

A production-oriented, server-authoritative round framework for Roblox experiences, built with Rojo + Git.

This is a real system design, not a snippet: explicit states, controlled transitions, server-owned outcomes, and a testable core.

## Why this exists

Most Roblox round systems fail in the same ways:

- Scattered booleans (`intermission`, `roundActive`, `gameOver`) that drift out of sync
- Clients deciding results (damage, rewards, wins) that exploiters can fake
- Profiles loaded on every spawn, with no session locking
- No tests, no docs, no handoff story

This framework addresses each one directly.

## Architecture

```
src/
├── server/
│   ├── RoundService.lua      -- owns the round lifecycle and state transitions
│   └── PlayerState.lua       -- per-player state, validated server-side
├── client/
│   └── RoundController.lua   -- listens to state changes, renders UI only
└── shared/
    ├── Constants.lua         -- states, timings, tunable values
    └── Remotes.lua           -- typed remote event names
tests/
└── RoundService.spec.lua     -- state machine tests
docs/
└── ARCHITECTURE.md           -- design decisions and guarantees
```

See `docs/ARCHITECTURE.md` for the full design.

## Guarantees

1. **Client requests, server decides.** Damage, rewards and win conditions are computed on the server.
2. **Explicit states.** Lobby → Intermission → InProgress → Results → Lobby, with one entry point for transitions.
3. **Session-locked profiles.** A player's profile is loaded once, bound to one server, and released on leave.
4. **Testable.** The state machine is a pure module with unit tests.

## Usage

```lua
local RoundService = require(script.RoundService)
RoundService:Start()
```

## Author

IN BO — Roblox/Luau developer, 4+ years. Portfolio: https://inbodev.com/
