package utils;

class GameData
{
	public static var lastPlayerHealth:Float = 0;
	public static var lastEnemyHealth:Float = 0;

	public static var originalBossHealth:Float = 0;
	public static var enemyHealth:Float = 0;
	public static var playerHealth:Float = 90;
	public static var room:String = "";
	public static var soulMode:String = "red";
	public static var roomOriginalX:Float = 0;
	public static var roomOriginalY:Float = 0;
	public static var playerX:Float = 0;
	public static var playerY:Float = 0;
	public static var roomScale:Float = 100;
	public static var canWalk:Bool = true;
	public static var worldType:String = "dark";
	public static var pendingDialogue:String = "";

	public static function resetSession():Void
	{
		lastPlayerHealth = 0;
		lastEnemyHealth = 0;
	}
}