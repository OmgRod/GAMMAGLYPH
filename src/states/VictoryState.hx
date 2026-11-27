package states;

import utils.GameData;
#if NEWGROUNDS_ON
import utils.NewgroundsHelper;
#end

class VictoryState extends BasePostBattleState
{
	public function new(bossId:String)
	{
		super(bossId, "assets/costumes/win.png", "assets/sounds/fanfare.ogg");
	}

	override public function create():Void
	{
		GameData.wins++;
		#if NEWGROUNDS_ON
		NewgroundsHelper.reportWin(bossId);
		#end
		super.create();
	}
}
