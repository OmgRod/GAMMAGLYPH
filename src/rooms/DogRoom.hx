package rooms;

import flixel.FlxG;
import states.TitleState;
import states.WalkingState;
import utils.AchievementHelper;
import utils.GameData;

class DogRoom extends BaseRoom
{
	public static function checkDogUnlock():Void
	{
		if (GameData.wins >= 5)
		{
			GameData.dogUnlocked = true;
			AchievementHelper.unlock("dog");
		}
		else
		{
			GameData.dogUnlocked = false;
		}
	}

	public static function onExitTrigger(state:WalkingState):Void
	{
		state.stopRoomMusic();
		FlxG.switchState(() -> new TitleState());
	}
}
