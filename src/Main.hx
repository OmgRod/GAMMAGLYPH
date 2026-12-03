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

		addChild(new FlxGame(640, 480, SplashState, 30, 30, false));
		MusicManager.init();
		Cursor.init();

		FlxG.autoPause = true;

		initSaveData();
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
		#if desktop
		DiscordRPC.init("1578119587407335476");
		DiscordRPC.setPresence({
			details: "Starting GAMMAGLYPH",
			largeImageKey: "icon",
			largeImageText: "GAMMAGLYPH",
			startTimestamp: Date.now().getTime() / 1000
		});
		lime.app.Application.current.onExit.add(function(_)
		{
			DiscordRPC.shutdown();
		});
		#end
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