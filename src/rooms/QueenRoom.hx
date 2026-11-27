package rooms;

import states.WalkingState;

class QueenRoom extends BaseRoom
{
	public static inline var QUEEN_BASE_X:Float = 518;
	public static inline var QUEEN_BASE_Y:Float = 100;

	public function startFight(state:WalkingState):Void
	{
		startBattle(state, "queen");
	}
}
