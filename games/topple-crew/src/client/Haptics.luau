-- Haptic pulses on devices that have them (phones, controllers). The plan is FxPlan.haptics and FxPlan.blastHaptic
-- (unit tested); this only plays it. HapticService maps Gamepad1 to the device's own hardware, scales every pulse by the
-- player's haptic setting, and has nothing to drive in Studio, so this is a no-op there. Like sound, a haptic must never
-- cost a round: every call is protected, and a failure is reported once as a warning.

local HapticService = game:GetService("HapticService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FxPlan = require(ReplicatedStorage.Shared.FxPlan)

local Haptics = {}

local DEVICE = Enum.UserInputType.Gamepad1
local generation = { Small = 0, Large = 0 } -- so a late "stop" never cuts a newer pulse short
local warned = false

-- One pulse, `{ motor = "Small" | "Large", strength = 0..1, seconds }`.
function Haptics.pulse(pulse)
	local ok, err = pcall(function()
		local motor = Enum.VibrationMotor[pulse.motor]
		if not HapticService:IsVibrationSupported(DEVICE) or not HapticService:IsMotorSupported(DEVICE, motor) then
			return
		end
		generation[pulse.motor] += 1
		local mine = generation[pulse.motor]
		HapticService:SetMotor(DEVICE, motor, pulse.strength)
		task.delay(pulse.seconds, function()
			if generation[pulse.motor] == mine then
				pcall(HapticService.SetMotor, HapticService, DEVICE, motor, 0)
			end
		end)
	end)
	if not ok and not warned then
		warned = true
		warn(`Haptics: a pulse failed: {err}`)
	end
end

function Haptics.plant()
	Haptics.pulse(FxPlan.haptics.plant)
end

function Haptics.remove()
	Haptics.pulse(FxPlan.haptics.remove)
end

function Haptics.press()
	Haptics.pulse(FxPlan.haptics.press)
end

function Haptics.tick()
	Haptics.pulse(FxPlan.haptics.tick)
end

function Haptics.star()
	Haptics.pulse(FxPlan.haptics.star)
end

function Haptics.blast(charges)
	Haptics.pulse(FxPlan.blastHaptic(charges))
end

return Haptics
