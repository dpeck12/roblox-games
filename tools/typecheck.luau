--[[
	Type-checks the game code with luau-lsp (the Luau type checker plus
	Roblox's API types). Exits 1 on any error, so CI can use it.

		lune run tools/typecheck

	Needs rojo, lune and luau-lsp on PATH (`rokit install`) and network access
	the first time, to download Roblox's API type definitions. They are cached
	in build/ and pinned to the installed luau-lsp version, so a CI run today
	and one next month check against the same types.

	Scope: games/*/src and packages. Not tools/: those are Lune scripts and
	need Lune's own type definitions (a separate job if wanted).
]]

local fs = require("@lune/fs")
local net = require("@lune/net")
local process = require("@lune/process")

local GAMES = { "topple-crew", "practice-obby" }
local DEFINITIONS = "build/globalTypes.d.luau"

local function run(program, args)
	local result = process.exec(program, args)
	if not result.ok then
		print(result.stdout)
		print(result.stderr)
	end
	return result
end

if not fs.isDir("build") then
	fs.writeDir("build")
end

-- 1. Roblox API type definitions, pinned to the luau-lsp version.
local version = string.gsub(process.exec("luau-lsp", { "--version" }).stdout, "%s+", "")
local versionFile = "build/globalTypes.version"
local haveVersion = fs.isFile(versionFile) and fs.readFile(versionFile) or ""
if not fs.isFile(DEFINITIONS) or haveVersion ~= version then
	local url = `https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/{version}/scripts/globalTypes.None.d.luau`
	local response = net.request(url)
	if not response.ok then
		print(`could not download type definitions from {url} ({response.statusCode})`)
		process.exit(1)
	end
	fs.writeFile(DEFINITIONS, response.body)
	fs.writeFile(versionFile, version)
end

-- 2. One sourcemap and one analysis per game, from inside the game folder,
--    because luau-lsp resolves the sourcemap's file paths from the working directory.
local failed = false
for _, game in GAMES do
	local dir = `games/{game}`
	local project = `{dir}/default.project.json`
	if not fs.isFile(project) then
		continue
	end
	local sourcemap = `build/sourcemap-{game}.json`
	if not run("rojo", { "sourcemap", project, "-o", sourcemap }).ok then
		process.exit(1)
	end

	local root = process.cwd
	local result = process.exec("luau-lsp", {
		"analyze",
		`--definitions=@roblox={root}build/globalTypes.d.luau`,
		`--sourcemap={root}{sourcemap}`,
		"--platform=roblox",
		"src",
		`{root}packages`,
	}, { cwd = dir })

	local problems = {}
	for line in string.gmatch(result.stderr .. "\n" .. result.stdout, "[^\r\n]+") do
		if not string.find(line, "^%[INFO%]") and not string.find(line, "^%[WARN%] client does not allow") then
			table.insert(problems, line)
		end
	end
	if #problems > 0 or not result.ok then
		failed = true
		print(`[FAIL] {game}`)
		print(table.concat(problems, "\n"))
	else
		print(`[PASS] {game}: no type errors`)
	end
end

if failed then
	process.exit(1)
end
