package utils;

class DiscordHelper
{
	public static inline var APP_ID:String = "1578119587407335476";
	public static inline var ITCH_URL:String = "https://omgrod.itch.io/gammaglyph";

	#if desktop
	private static var sessionStartTimestamp:Float = 0;
	#end

	public static function init():Void
	{
		#if desktop
		sessionStartTimestamp = Date.now().getTime() / 1000;
		DiscordRPC.init(APP_ID);
		setPresence("Starting GAMMAGLYPH", null, sessionStartTimestamp);
		lime.app.Application.current.onExit.add(function(_)
		{
			DiscordRPC.shutdown();
		});
		#end
	}

	public static function setPresence(details:String, ?state:String, ?startTimestamp:Float):Void
	{
		#if desktop
		var ts = (startTimestamp != null && startTimestamp > 0) ? startTimestamp : sessionStartTimestamp;
		DiscordRPC.setPresence({
			details: details,
			state: state,
			largeImageKey: "icon",
			largeImageText: "GAMMAGLYPH",
			startTimestamp: ts,
			buttons: [
				{
					label: "Download GAMMAGLYPH",
					url: ITCH_URL
				}
			]
		});
		#end
	}

	public static function setBattlePresence(bossName:String, playerHp:Float, maxPlayerHp:Float, bossHp:Float, maxBossHp:Float, round:Int, startTimestamp:Float):Void
	{
		#if desktop
		var pHp = Std.int(Math.max(0, Math.ceil(playerHp)));
		var pMax = Std.int(Math.max(1, Math.ceil(maxPlayerHp)));
		var bHp = Std.int(Math.max(0, Math.ceil(bossHp)));
		var bMax = Std.int(Math.max(1, Math.ceil(maxBossHp)));

		var details = 'Fighting $bossName (Round $round)';
		var state = 'HP: $pHp/$pMax | Boss: $bHp/$bMax';
		setPresence(details, state, startTimestamp);
		#end
	}
}
