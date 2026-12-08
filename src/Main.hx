package;

import flixel.FlxG;
import flixel.FlxGame;
import openfl.display.Sprite;
import states.SplashState;
import utils.Cursor;
import utils.GameData;
import utils.DebugSettings;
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

		GameData.initSave();
		#if debug
		DebugSettings.loadFromSave();
		#end

		var targetFps = GameData.targetFps > 0 ? GameData.targetFps : 30;
		FlxG.updateFramerate = targetFps;
		FlxG.drawFramerate = targetFps;

		addChild(new FlxGame(640, 480, SplashState, 240, 240, false));
		MusicManager.init();
		Cursor.init();
		utils.FpsCounter.init();

		FlxG.autoPause = true;

		initNewgrounds();
		initDiscordRPC();
		initGooglePlayGames();
	}

	private function initGooglePlayGames():Void
	{
		#if (android && GOOGLE_PLAY_GAMES)
		Google_play_games.init();
		#end
	}

	private function initDiscordRPC():Void
	{
		utils.DiscordHelper.init();
	}

	private function initSaveData():Void
	{
		GameData.initSave();
		#if debug
		DebugSettings.loadFromSave();
		#end
	}

	private function initNewgrounds():Void
	{
		#if NEWGROUNDS_ON
		NG.createAndCheckSession("62455:9yZMY1ur");
		NG.core.setupEncryption("IcSJJdIrOdRVMACd+4Ojcg==", Cipher.AES_128);
		NG.core.onLogin.add(function()
		{
			trace("Newgrounds session ready! User: " + (NG.core.user != null ? NG.core.user.name : "Guest"));
			NG.core.requestMedals();
		});
		#end
	}
}