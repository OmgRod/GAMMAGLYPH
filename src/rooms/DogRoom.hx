package rooms;

import flixel.FlxG;
import states.TitleState;
import states.WalkingState;
import utils.GameData;
#if NEWGROUNDS_ON
import utils.NewgroundsHelper;
#end

class DogRoom extends BaseRoom
{
	public static function checkDogUnlock():Void
	{
		if (GameData.wins >= 5)
		{
			GameData.dogUnlocked = true;
			#if NEWGROUNDS_ON
			NewgroundsHelper.unlockMedal(91216);
			#end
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
