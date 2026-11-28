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

	public static function initSave():Void
	{
		FlxG.save.bind("GammaglyphSave", "omgrod");

		if (FlxG.save.data.launches == null) FlxG.save.data.launches = 0;
		if (FlxG.save.data.wins == null) FlxG.save.data.wins = 0;
		if (FlxG.save.data.spoilersAllowed == null) FlxG.save.data.spoilersAllowed = false;
		if (FlxG.save.data.dogUnlocked == null) FlxG.save.data.dogUnlocked = false;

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
		FlxG.save.flush();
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
