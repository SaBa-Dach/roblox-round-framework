# Architecture — Round-Based Framework

## State machine

The round lifecycle is a strict state machine. Only `RoundService:Transition()` can change state, and only legal transitions are accepted.

```
Lobby -> Intermission -> InProgress -> Results -> Lobby
```

Illegal transitions (e.g. `Lobby -> InProgress`) are rejected and logged. This prevents the "two things running at once" class of bugs that boolean flags cause.

## Ownership

| Concern | Owner | Why |
|---|---|---|
| Round state | Server | Clients can be exploited; server is source of truth |
| Damage / rewards | Server | Never trust a client-sent result |
| UI feedback | Client | Render only; emits intents (`AttackRequest`) |
| Player data | Server | Loaded once, session-locked, reconciled, released |

## Client protocol

The client sends **intents**, never results:

- `AttackRequest(target)` — "I attacked this player"
- `ReadyRequest()` — "I'm ready for the round"

The server validates each intent (range, cooldown, state, role) before applying anything. Invalid intents are silently dropped and counted for diagnostics.

## Data lifecycle

1. `LoadProfileAsync` on join
2. `AddUserId` + `Reconcile` (new fields get defaults)
3. Listen to release → kick if released elsewhere
4. On leave → `Release()`
5. Client receives a **sanitized replica** (public fields only), never the raw profile

## Testing

The state machine is a pure module (no Roblox globals in its core), so transitions can be unit tested. `tests/RoundService.spec.lua` covers:

- legal transitions succeed
- illegal transitions are rejected
- events fire on entry/exit
- round cannot start with too few players

## Handoff

Rojo maps `src/` into `ServerScriptService` and `ReplicatedStorage`. Modules are grouped by responsibility. Another developer can pick this up without reverse-engineering hidden state.
