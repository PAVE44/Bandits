local root = arg and arg[1] or "."
local file = assert(io.open(root .. "\\42.22\\media\\lua\\client\\BanditUpdate.lua", "r"))
local source = file:read("*a")
file:close()
local first = assert(source:find("local ClearTaskActionStates", 1, true))
local last = assert(source:find("-- manages endurance regain tasks", first, true))
local manage = assert((loadstring or load)(source:sub(first, last - 1) .. "\nreturn ManageActionState"))()

Bandit = {ClearTasks = function(npc) npc.cleared = npc.cleared + 1 end}
local npc = {state = "vehiclecollision-bumped", timer = 1, collision = true, cleared = 0}
function npc:getActionStateName() return self.state end
function npc:getStateEventDelayTimer() return self.timer end
function npc:setVehicleCollision(value) self.collision = value end

assert(manage(npc) == false and npc.collision, "an active stagger must finish normally")
for _, timer in ipairs({0, -1}) do
    npc.timer, npc.collision = timer, true
    assert(manage(npc) == false and not npc.collision, "expired minor staggers must clear stale contact")
end
npc.collision = true
npc.timer = 1
assert(manage(npc) == false and npc.collision, "a new collision must retain its reaction")
for _, state in ipairs({"vehiclecollision-staggerback", "vehiclecollision-falldown", "vehiclecollision-onground", "vehiclecollision-ragdoll"}) do
    npc.state, npc.timer, npc.collision = state, -1, true
    assert(manage(npc) == false and npc.collision, "other collision reactions must be unchanged")
end
assert(npc.cleared == 8, "collision states must continue to suspend NPC tasks")
print("Vehicle collision minor stagger recovery tests passed")
