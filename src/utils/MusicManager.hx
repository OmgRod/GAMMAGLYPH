package utils;

import flixel.FlxG;
import flixel.FlxState;
import states.AchievementsState;
import states.CreditsState;
import states.TitleState;
import states.FightSelectState;
import states.SettingsState;
import states.LanguageState;
import states.StatsState;
#if NEWGROUNDS_ON
import states.LeaderboardState;
import states.CloudSaveState;
#end

class MusicManager
{
	public static var currentTrack(default, null):String = "";

	public static var MENU_TRACKS:Array<String> = [
		"assets/sounds/title/beforeTheStory.ogg",
		"assets/sounds/title/faintGlow.ogg",
		"assets/sounds/title/chapter4.ogg"
	];

	private static var initialized:Bool = false;

	public static function init():Void
	{
		if (initialized)
			return;

		initialized = true;

		FlxG.signals.preStateCreate.add((nextState:FlxState) -> {
			if (isMenuState(nextState))
			{
				playMenuTheme();
			}
			else if (isAnyPlaying(MENU_TRACKS))
			{
				stop();
			}
		});
	}

	private static function isMenuState(state:FlxState):Bool
	{
		return Std.isOfType(state, TitleState)
			|| Std.isOfType(state, AchievementsState)
			|| Std.isOfType(state, CreditsState)
			|| Std.isOfType(state, SettingsState)
			|| Std.isOfType(state, StatsState)
			|| Std.isOfType(state, FightSelectState)
			|| Std.isOfType(state, LanguageState)
			#if NEWGROUNDS_ON
			|| Std.isOfType(state, LeaderboardState)
			|| Std.isOfType(state, CloudSaveState)
			#end;
	}

	public static function playMenuTheme(volume:Float = 1.0):Void
	{
		if (isAnyPlaying(MENU_TRACKS))
		{
			return;
		}

		var chosen:String = FlxG.random.getObject(MENU_TRACKS);
		play(chosen, volume, true);
	}

	public static function play(path:String, volume:Float = 1.0, looped:Bool = true, forceRestart:Bool = false):Void
	{
		if (!forceRestart && isPlaying(path))
		{
			return;
		}

		currentTrack = path;
		FlxG.sound.playMusic(path, volume, looped);
	}

	public static function isPlaying(path:String):Bool
	{
		return currentTrack == path && FlxG.sound.music != null && FlxG.sound.music.playing;
	}

	public static function isAnyPlaying(paths:Array<String>):Bool
	{
		if (FlxG.sound.music == null || !FlxG.sound.music.playing)
		{
			return false;
		}

		for (p in paths)
		{
			if (currentTrack == p)
			{
				return true;
			}
		}
		return false;
	}

	public static function stop():Void
	{
		currentTrack = "";
		if (FlxG.sound.music != null)
		{
			FlxG.sound.music.stop();
		}
	}
}