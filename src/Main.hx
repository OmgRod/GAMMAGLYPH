package;

import flixel.FlxG;
import flixel.FlxGame;
import flixel.FlxSprite;
import openfl.display.Sprite;
import states.SplashState;
import utils.Cursor;
import utils.MusicManager;

class Main extends Sprite
{
	public function new()
	{
		super();

		addChild(new FlxGame(640, 480, SplashState, 30, 30, false));
		MusicManager.init();
		Cursor.init();

		FlxG.autoPause = true;

		initSaveData();
	}

	private function initSaveData():Void
	{
		FlxG.save.bind("GammaglyphSave", "omgrod");

		if (FlxG.save.data.launches == null)
		{
			FlxG.save.data.launches = 0;
		}
		if (FlxG.save.data.wins == null)
		{
			FlxG.save.data.wins = 0;
		}
		if (FlxG.save.data.spoilersAllowed == null)
		{
			FlxG.save.data.spoilersAllowed = false;
		}

		FlxG.save.data.launches++;
		FlxG.save.flush();
	}
}