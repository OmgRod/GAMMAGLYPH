package states;

import utils.AchievementHelper;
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
		GameData.addBossWin(bossId);
		AchievementHelper.unlock(bossId);
		#if NEWGROUNDS_ON
		NewgroundsHelper.reportWin(bossId);
		#end
		super.create();
	}
}
