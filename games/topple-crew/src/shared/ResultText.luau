--!strict
--[[
	The words on the results card: a title, a detail line and a tip that names the one next thing that
	would earn another star. Pure (no Instances), so it is unit tested (ResultText_Test).

	Stars (docs/games/topple-crew.md): 1 for enough of the tower on target, +1 for an untouched café,
	+1 for a spare charge. A player should never have to guess why they got the score they did (#39).
]]

local ResultText = {}

export type Outcome = { stars: number, onTarget: number, cafeSafe: boolean, spare: number }

-- outcome = { stars, onTarget (0-1), cafeSafe, spare }; share = the on-target share a star needs (0-1).
-- Returns { title, detail, tip }.
function ResultText.explain(outcome: Outcome, share: number)
	local percent = math.round(outcome.onTarget * 100)
	local needed = math.round(share * 100)
	if outcome.stars == 0 then
		return {
			title = "So close",
			detail = `{percent}% on target, need {needed}%`,
			tip = `Land {needed}% of the tower on the target. Blast the side it should fall towards.`,
		}
	end

	local cafeText = if outcome.cafeSafe then "café safe" else "café hit"
	local tip
	if not outcome.cafeSafe then
		tip = "Keep every block off the café for a bonus star."
	elseif outcome.spare <= 0 then
		tip = "Leave a charge unused for a bonus star."
	else
		tip = "Perfect drop!"
	end
	return {
		title = if outcome.cafeSafe then "Café saved!" else "Nice drop!",
		detail = `{percent}% on target · {cafeText} · {outcome.spare} spare`,
		tip = tip,
	}
end

return ResultText
