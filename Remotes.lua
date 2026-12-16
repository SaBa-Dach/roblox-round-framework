-- Central registry of remote names.
-- Both sides require this module, so a rename happens in one place.

return {
	StateChanged = "Round_StateChanged",
	AttackRequest = "Round_AttackRequest",
	ReadyRequest = "Round_ReadyRequest",
	ProfileReplica = "Round_ProfileReplica",
}
