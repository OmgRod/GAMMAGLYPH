package utils;

import flixel.FlxG;

enum BattlePhase
{
	PLAYER;
	WHEEL;
	ENEMY;
	VICTORY;
	GAME_OVER;
}

enum AttackType
{
	NORMAL;
	IMPOSSIBLE;
	RANDOM_BUTTONS;
}

class GameData
{
	public static var lastPlayerHealth:Float = 0;
	public static var lastEnemyHealth:Float = 0;

	public static var originalBossHealth:Float = 0;
	public static var enemyHealth:Float = 0;
	public static var playerHealth:Float = 90;
	public static var maxPlayerHealth:Float = 90;
	public static var activeBoss:String = "king";

	public static var room:String = "";
	public static var soulMode:String = "red";
	public static var playerX:Float = 0;
	public static var playerY:Float = 0;
	public static var roomScale:Float = 100;
	public static var canWalk:Bool = true;
	public static var worldType:String = "dark";
	public static var pendingDialogue:String = "";

	public static var battlePhase:BattlePhase = PLAYER;
	public static var canMoveSoul:Bool = false;
	public static var attackOnHold:Bool = false;

	public static var winningIndex:Int = 0;
	public static var playerLostDamage:Bool = false;
	public static var attackNerfed:Bool = false;
	public static var invertControls:Bool = false;
	public static var magneticSoul:Bool = false;

	public static var launches(get, set):Int;
	public static var wins(get, set):Int;
	public static var spoilersAllowed(get, set):Bool;
	public static var dogUnlocked(get, set):Bool;
	public static var targetFps(get, set):Int;
	public static var fpsCounter(get, set):Bool;
	public static var lang(get, set):String;

	public static function initSave():Void
	{
		FlxG.save.bind("GammaglyphSave", "omgrod");

		if (FlxG.save.data.launches == null) FlxG.save.data.launches = 0;
		if (FlxG.save.data.wins == null) FlxG.save.data.wins = 0;
		if (FlxG.save.data.spoilersAllowed == null) FlxG.save.data.spoilersAllowed = false;
		if (FlxG.save.data.dogUnlocked == null) FlxG.save.data.dogUnlocked = false;
		if (FlxG.save.data.targetFps == null) FlxG.save.data.targetFps = 30;
		if (FlxG.save.data.fpsCounter == null) FlxG.save.data.fpsCounter = false;
		if (FlxG.save.data.bossWins == null) FlxG.save.data.bossWins = {};
		if (FlxG.save.data.achievements == null) FlxG.save.data.achievements = [];
		if (FlxG.save.data.lang == null) FlxG.save.data.lang = "en-US";
		#if NEWGROUNDS_ON
		if (FlxG.save.data.activeCloudSlot == null) FlxG.save.data.activeCloudSlot = 0;
		#end

		FlxG.save.data.launches++;
		FlxG.save.flush();
	}

	public static function resetSave():Void
	{
		FlxG.save.erase();
		FlxG.save.bind("GammaglyphSave", "omgrod");
		FlxG.save.data.launches = 1;
		FlxG.save.data.wins = 0;
		FlxG.save.data.spoilersAllowed = false;
		FlxG.save.data.dogUnlocked = false;
		FlxG.save.data.targetFps = 30;
		FlxG.save.data.fpsCounter = false;
		FlxG.save.data.bossWins = {};
		FlxG.save.data.achievements = [];
		FlxG.save.data.lang = "en-US";
		#if NEWGROUNDS_ON
		FlxG.save.data.activeCloudSlot = 0;
		#end
		FlxG.save.flush();
	}

	#if NEWGROUNDS_ON
	public static var activeCloudSlot(get, set):Int;

	private static inline function get_activeCloudSlot():Int
	{
		return (FlxG.save.data.activeCloudSlot != null) ? FlxG.save.data.activeCloudSlot : 0;
	}

	private static inline function set_activeCloudSlot(value:Int):Int
	{
		FlxG.save.data.activeCloudSlot = value;
		FlxG.save.flush();
		return value;
	}
	#end

	public static function getBossWins(bossId:String):Int
	{
		if (FlxG.save.data.bossWins == null)
			return 0;
		var key = bossId.toLowerCase();
		var val:Dynamic = Reflect.field(FlxG.save.data.bossWins, key);
		return (val != null) ? cast val : 0;
	}

	public static function addBossWin(bossId:String):Void
	{
		if (FlxG.save.data.bossWins == null)
			FlxG.save.data.bossWins = {};
		var key = bossId.toLowerCase();
		var current = getBossWins(key);
		Reflect.setField(FlxG.save.data.bossWins, key, current + 1);
		FlxG.save.flush();
	}

	public static function hasAchievement(id:String):Bool
	{
		if (FlxG.save.data.achievements == null)
			return false;
		var list:Array<String> = cast FlxG.save.data.achievements;
		return list.indexOf(id.toLowerCase()) != -1;
	}

	public static function unlockAchievement(id:String):Bool
	{
		if (FlxG.save.data.achievements == null)
			FlxG.save.data.achievements = [];
		var list:Array<String> = cast FlxG.save.data.achievements;
		var key = id.toLowerCase();
		if (list.indexOf(key) != -1)
			return false;
		list.push(key);
		FlxG.save.flush();
		return true;
	}

	public static function exportSaveJson():String
	{
		return haxe.Json.stringify({
			launches: launches,
			wins: wins,
			spoilersAllowed: spoilersAllowed,
			dogUnlocked: dogUnlocked,
			bossWins: FlxG.save.data.bossWins != null ? FlxG.save.data.bossWins : {},
			achievements: FlxG.save.data.achievements != null ? FlxG.save.data.achievements : []
		});
	}

	public static function importSaveJson(jsonStr:String):Bool
	{
		if (jsonStr == null || jsonStr == "")
			return false;
		try
		{
			var data:Dynamic = haxe.Json.parse(jsonStr);
			if (data.launches != null) FlxG.save.data.launches = data.launches;
			if (data.wins != null) FlxG.save.data.wins = data.wins;
			if (data.spoilersAllowed != null) FlxG.save.data.spoilersAllowed = data.spoilersAllowed;
			if (data.dogUnlocked != null) FlxG.save.data.dogUnlocked = data.dogUnlocked;
			if (data.bossWins != null) FlxG.save.data.bossWins = data.bossWins;
			if (data.achievements != null) FlxG.save.data.achievements = data.achievements;
			FlxG.save.flush();
			return true;
		}
		catch (e:Dynamic)
		{
			trace('[GameData] Failed to import save JSON: $e');
			return false;
		}
	}

	private static inline function get_launches():Int
	{
		return (FlxG.save.data.launches != null) ? FlxG.save.data.launches : 0;
	}

	private static inline function set_launches(value:Int):Int
	{
		FlxG.save.data.launches = value;
		FlxG.save.flush();
		return value;
	}

	private static inline function get_wins():Int
	{
		return (FlxG.save.data.wins != null) ? FlxG.save.data.wins : 0;
	}

	private static inline function set_wins(value:Int):Int
	{
		FlxG.save.data.wins = value;
		FlxG.save.flush();
		return value;
	}

	private static inline function get_spoilersAllowed():Bool
	{
		return (FlxG.save.data.spoilersAllowed != null) ? FlxG.save.data.spoilersAllowed : false;
	}

	private static inline function set_spoilersAllowed(value:Bool):Bool
	{
		FlxG.save.data.spoilersAllowed = value;
		FlxG.save.flush();
		return value;
	}

	private static inline function get_dogUnlocked():Bool
	{
		return (FlxG.save.data.dogUnlocked != null) ? FlxG.save.data.dogUnlocked : false;
	}

	private static inline function set_dogUnlocked(value:Bool):Bool
	{
		FlxG.save.data.dogUnlocked = value;
		FlxG.save.flush();
		return value;
	}

	private static inline function get_targetFps():Int
	{
		return (FlxG.save.data.targetFps != null) ? FlxG.save.data.targetFps : 30;
	}

	private static inline function set_targetFps(value:Int):Int
	{
		FlxG.save.data.targetFps = value;
		FlxG.save.flush();
		return value;
	}

	private static inline function get_fpsCounter():Bool
	{
		return (FlxG.save.data.fpsCounter != null) ? FlxG.save.data.fpsCounter : false;
	}

	private static inline function set_fpsCounter(value:Bool):Bool
	{
		FlxG.save.data.fpsCounter = value;
		FlxG.save.flush();
		return value;
	}

	private static inline function get_lang():String
	{
		return (FlxG.save.data.lang != null) ? FlxG.save.data.lang : "en-US";
	}

	private static inline function set_lang(value:String):String
	{
		FlxG.save.data.lang = value;
		FlxG.save.flush();
		return value;
	}

	public static function resetSession():Void
	{
		lastPlayerHealth = 0;
		lastEnemyHealth = 0;
	}

	public static function resetWheelModifiers():Void
	{
		winningIndex = 0;
		playerLostDamage = false;
		attackNerfed = false;
		invertControls = false;
		magneticSoul = false;
	}

	public static function initBossStats(bossId:String, ?defaultPlayerHp:Float = 90):Void
	{
		activeBoss = bossId;
		switch (bossId)
		{
			case "king":
				originalBossHealth = 2800;
			case "queen":
				originalBossHealth = 1510;
			case "jevil":
				originalBossHealth = 3400;
			case "spamton":
				originalBossHealth = 4809;
			default:
				originalBossHealth = 2000;
		}
		enemyHealth = originalBossHealth;
		if (playerHealth <= 0)
		{
			playerHealth = defaultPlayerHp;
		}
		if (maxPlayerHealth <= 0)
		{
			maxPlayerHealth = playerHealth;
		}
	}
}
