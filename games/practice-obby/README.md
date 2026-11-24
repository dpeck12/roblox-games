# Practice Obby

A small 10-stage obstacle course. Its job is to teach the whole Roblox pipeline: code in VS Code, Rojo sync, server vs client, saving progress, and publishing.

## How it works

- `src/server/CourseBuilder.luau` builds the course from code when the place has no `Workspace.Course` folder. Build your own in Studio and it steps aside.
- `src/server/Progress.luau` holds the rules: checkpoints save your stage, kill parts reset you, and you come back on your saved stage.
- `src/client/StageToast.client.luau` runs on each player's device and shows "Stage 3" and "You finished!" messages.
- Progress is saved by `packages/server/PlayerData.luau`.

## Ideas to try (learning exercises)

1. Add a moving platform. Tip: move it with `TweenService` on the server and see what happens to players standing on it.
2. Add a timer that starts at stage 0 and stops at the finish, and save each player's best time.
3. Add a "skip stage" developer product. You'll learn how purchases work.
4. Make a stage in Studio by hand, tag it, and check that the rules still work.
