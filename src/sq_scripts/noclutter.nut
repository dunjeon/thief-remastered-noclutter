// No Clutter Pickup for Thief: The Dark Project Remastered
//
// Every physical object checks itself once when its script starts (mission
// start, save load, or when it is created). If it is clutter, the "Move"
// (pick up) flag is removed from its world frob action, so it no longer
// highlights or picks up.
//
// Clutter = can be picked up in the world, but its inventory type is Junk
// (it would only sit in your hands). Never blocked: crates/barrels, bodies
// (creatures), quest items (QuestItems archetype) and anything a mission
// objective targets (goal_target_N).
//
// Set NC_DEBUG to 1 to write "[NoClutter]" lines to darkscript.log.

const NC_DEBUG = 1;
const NC_MOVE = 1;       // FrobInfo world action bit: pick up / move
const NC_JUNK = 0;       // InvType value for Junk

class NoClutter extends SqRootScript
{
	function NCLog(s)
	{
		if (NC_DEBUG)
			print("[NoClutter] " + s);
	}

	function NCInherits(obj, arch)
	{
		local a = ObjID(arch);
		return a != 0 && Object.InheritsFrom(obj, a);
	}

	function NCIsGoalTarget(obj)
	{
		for (local i = 0; i < 64; i++)
		{
			local q = "goal_target_" + i;
			if (Quest.Exists(q) && Quest.Get(q) == obj)
				return true;
		}
		return false;
	}

	function NCIsClutter(obj)
	{
		if (!Property.Possessed(obj, "FrobInfo"))
			return false;
		local w = Property.Get(obj, "FrobInfo", "World Action");
		if (w == null || (w.tointeger() & NC_MOVE) == 0)
			return false;
		// No InvType means Junk too.
		if (Property.Possessed(obj, "InvType"))
		{
			local t = Property.Get(obj, "InvType");
			if (t != null && t.tointeger() != NC_JUNK)
				return false;
		}
		if (NCInherits(obj, "Creature") || NCInherits(obj, "Avatar")
			|| NCInherits(obj, "Barrel") || NCInherits(obj, "QuestItems"))
			return false;
		if (NCIsGoalTarget(obj))
			return false;
		return true;
	}

	function OnBeginScript()
	{
		// Defer: properties are safer to change once the sim is running.
		PostMessage(self, "NoClutterInit");
	}

	function OnNoClutterInit()
	{
		if (!NCIsClutter(self))
			return;
		local w = Property.Get(self, "FrobInfo", "World Action").tointeger();
		local inv = Property.Get(self, "FrobInfo", "Inv Action");
		local tool = Property.Get(self, "FrobInfo", "Tool Action");
		Property.Set(self, "FrobInfo", "World Action", w & ~NC_MOVE);
		Property.Set(self, "FrobInfo", "Inv Action", inv);
		Property.Set(self, "FrobInfo", "Tool Action", tool);
		NCLog("blocked " + self + " " + Object.GetName(Object.Archetype(self)));
	}
}
