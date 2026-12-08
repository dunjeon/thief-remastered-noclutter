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
// Also never blocked: junk near a pressure plate (within NC_PLATE_RADIUS).
// Some puzzles need junk as a weight, e.g. the broken Keeper statue pieces
// on the pedestals in The Haunted Cathedral. Plates register themselves in
// NCPlates: the first junk object to check after a round of BeginScripts
// scans object IDs 1..NC_MAX_OBJ once for pressure plates (plates don't get
// BeginScript on save load, so they can't register themselves).
//
// Set NC_DEBUG to 1 to write "[NoClutter]" lines to darkscript.log.

const NC_DEBUG = 0;
const NC_MOVE = 1;       // FrobInfo world action bit: pick up / move
const NC_JUNK = 0;       // InvType value for Junk
const NC_PLATE_RADIUS = 25.0;
const NC_MAX_OBJ = 8192;

// Object IDs of pressure plates, shared by all NoClutter instances. IDs are
// checked again before use, so stale ones from an earlier mission are harmless.
if (!("NCPlates" in getroottable()))
	::NCPlates <- {};
if (!("NCScanned" in getroottable()))
	::NCScanned <- false;
if (NC_DEBUG)
	print("[NoClutter] script file loaded");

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

	function NCPosStr(obj)
	{
		local v = Object.Position(obj);
		return format("%.1f %.1f %.1f", v.x, v.y, v.z);
	}

	function NCIsPlate(obj)
	{
		return Object.Exists(obj) && (Property.Possessed(obj, "PhysPPlat")
			|| NCInherits(obj, "PressPlate"));
	}

	function NCScanPlates()
	{
		::NCPlates = {};
		for (local i = 1; i <= NC_MAX_OBJ; i++)
		{
			if (NCIsPlate(i))
			{
				::NCPlates[i] <- true;
				NCLog("plate " + i + " " + Object.GetName(Object.Archetype(i)) + " at " + NCPosStr(i));
			}
		}
		::NCScanned = true;
		NCLog("scan found " + ::NCPlates.len() + " plates");
	}

	function NCNearPlate(obj)
	{
		local p = Object.Position(obj);
		foreach (plate, _ in ::NCPlates)
		{
			if (!NCIsPlate(plate))
				continue;
			local d = Object.Position(plate) - p;
			if (d.Length() <= NC_PLATE_RADIUS)
				return plate;
		}
		return 0;
	}

	function NCMoveBit(obj)
	{
		if (obj == 0 || !Property.Possessed(obj, "FrobInfo"))
			return 0;
		local w = Property.Get(obj, "FrobInfo", "World Action");
		return w == null ? 0 : (w.tointeger() & NC_MOVE);
	}

	// Junk that isn't a body, crate, quest item or objective target.
	function NCIsJunk(obj)
	{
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

	function NCSetMove(on)
	{
		local w = Property.Get(self, "FrobInfo", "World Action").tointeger();
		local inv = Property.Get(self, "FrobInfo", "Inv Action");
		local tool = Property.Get(self, "FrobInfo", "Tool Action");
		Property.Set(self, "FrobInfo", "World Action", on ? (w | NC_MOVE) : (w & ~NC_MOVE));
		Property.Set(self, "FrobInfo", "Inv Action", inv);
		Property.Set(self, "FrobInfo", "Tool Action", tool);
	}

	function OnBeginScript()
	{
		// New round of BeginScripts (mission start, save load, new object):
		// rescan plates before the next check.
		::NCScanned = false;
		// Defer: properties are safer to change once the sim is running.
		PostMessage(self, "NoClutterInit");
	}

	function OnNoClutterInit()
	{
		local has = NCMoveBit(self);
		local arch = NCMoveBit(Object.Archetype(self));
		if (!has && !arch)
			return;                     // never pickable
		if (!NCIsJunk(self))
			return;                     // not clutter: leave it alone
		if (!::NCScanned)
			NCScanPlates();
		local plate = NCNearPlate(self);
		if (plate != 0)
		{
			// Puzzle weight. Undo a block from an older version (saves).
			if (!has && arch)
			{
				NCSetMove(true);
				NCLog("restored " + self + " " + Object.GetName(Object.Archetype(self)) + " near plate " + plate);
			}
			else
				NCLog("kept " + self + " " + Object.GetName(Object.Archetype(self)) + " near plate " + plate);
			return;
		}
		if (!has)
		{
			NCLog("already blocked " + self + " " + Object.GetName(Object.Archetype(self)) + " plates known " + ::NCPlates.len());
			return;
		}
		NCSetMove(false);
		NCLog("blocked " + self + " " + Object.GetName(Object.Archetype(self)));
	}
}
