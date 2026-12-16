# Round-Based Game Framework (Luau)

A server-authoritative round framework for Roblox experiences, by IN BO.

Portfolio: https://inbodev.com/ | Hire (escrow + crypto): https://bloxg.com/marketplace/@inboscripts

## Why this exists

Most Roblox round systems fail the same way: scattered booleans drift out of sync, clients decide results that exploiters can fake, and there is no testable core or handoff story. This framework addresses each one.

## Files

| File | Purpose |
|---|---|
| `RoundService.lua` | Owns the round lifecycle. The only module allowed to change state. Validates attack intents (range, cooldown, state). |
| `PlayerState.lua` | Per-player state: readiness, role, attack cooldown, alive flag. |
| `RoundController.lua` | Client side. Renders UI from state changes and sends **intents only**. |
| `Constants.lua` | State names, legal transitions, timings and attack tuning. |
| `Remotes.lua` | Central registry of remote names, used by both sides. |
| `RoundService.spec.lua` | Unit tests for the state machine core. |
| `ARCHITECTURE.md` | Design decisions, guarantees and testing notes. |

## Guarantees

1. Client requests, server decides. Damage and win conditions are computed server-side.
2. Explicit states: Lobby -> Intermission -> InProgress -> Results -> Lobby, one entry point for transitions.
3. Illegal transitions are rejected and logged, not silently ignored.
4. Testable core: the transition rules are pure and covered by unit tests.

## Usage

Require `RoundService.lua` on the server and call `RoundService:Start()`. Require `RoundController.lua` on the client and call `:Start()`. Point `Constants.lua` and `Remotes.lua` at your ReplicatedStorage layout.

## Author

IN BO - Roblox/Luau developer, 4+ years, 13 documented projects at https://inbodev.com/
