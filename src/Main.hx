package;

import flixel.FlxG;
import flixel.FlxGame;
import openfl.display.Sprite;
import states.SplashState;
import utils.Cursor;
import utils.MusicManager;
#if NEWGROUNDS_ON
import io.newgrounds.NG;
import io.newgrounds.crypto.Cipher;
#end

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
		initNewgrounds();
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
		if (FlxG.save.data.dogUnlocked == null)
		{
			FlxG.save.data.dogUnlocked = false;
		}

		FlxG.save.data.launches++;
		FlxG.save.flush();
	}

	private function initNewgrounds():Void
	{
		#if NEWGROUNDS_ON
		NG.createAndCheckSession("62455:9yZMY1ur");
		NG.core.setupEncryption("IcSJJdlrOdRVMACd+4Ojcg==", Cipher.AES_128);
		NG.core.onLogin.add(function()
		{
			trace("Newgrounds session ready! User: " + (NG.core.user != null ? NG.core.user.name : "Guest"));
			NG.core.requestMedals();
		});
		#end
	}
}