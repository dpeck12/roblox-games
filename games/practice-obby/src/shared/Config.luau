-- Names and settings shared by server and client code.
return table.freeze({
	-- Checkpoints are SpawnLocations with this tag and a Stage number attribute.
	CHECKPOINT_TAG = "Checkpoint",
	STAGE_ATTRIBUTE = "Stage",

	-- Any part with this tag kills on touch.
	KILL_TAG = "KillPart",

	-- Set on Workspace by the server so clients know the last stage.
	FINAL_STAGE_ATTRIBUTE = "FinalStage",

	-- Change the version suffix to start everyone's progress from scratch.
	DATA_STORE = "PracticeObby_v1",

	RESPAWN_SECONDS = 1,
})
