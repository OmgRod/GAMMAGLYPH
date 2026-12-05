package;

#if desktop
import sys.thread.Thread;
#end

typedef DiscordButton =
{
	var label:String;
	var url:String;
}

typedef DiscordPresence =
{
	@:optional var type:Int;
	@:optional var details:String;
	@:optional var state:String;
	@:optional var startTimestamp:Float;
	@:optional var endTimestamp:Float;
	@:optional var largeImageKey:String;
	@:optional var largeImageText:String;
	@:optional var smallImageKey:String;
	@:optional var smallImageText:String;
	@:optional var partyId:String;
	@:optional var partySize:Int;
	@:optional var partyMax:Int;
	@:optional var joinSecret:String;
	@:optional var spectateSecret:String;
	@:optional var matchSecret:String;
	@:optional var buttons:Array<DiscordButton>;
	@:optional var instance:Bool;
}

class DiscordRPC
{
	public static var onReady:Void->Void = null;
	public static var onDisconnected:String->Void = null;
	public static var onError:String->Void = null;

	#if desktop
	private static var connected:Bool = false;
	private static var running:Bool = false;
	private static var pendingPresence:DiscordPresence = null;
	#end

	public static function init(appClientId:String):Void
	{
		#if desktop
		if (running)
			return;

		running = true;
		Discord_rpc.init(appClientId);

		Thread.create(function():Void
		{
			var retryTicks:Int = 0;
			while (running)
			{
				Discord_rpc.runCallbacks();

				while (true)
				{
					final evt:String = Discord_rpc.pollEvent();
					if (evt == null)
						break;

					if (evt == "READY")
					{
						retryTicks = 0;
						handleReady();
					}
					else if (StringTools.startsWith(evt, "DISCONNECTED:"))
					{
						handleDisconnected(evt.substr("DISCONNECTED:".length));
					}
					else if (StringTools.startsWith(evt, "ERROR:"))
					{
						handleError(evt.substr("ERROR:".length));
					}
				}

				if (!connected && running)
				{
					retryTicks++;
					if (retryTicks >= 3)
					{
						retryTicks = 0;
						Discord_rpc.shutdown();
						Discord_rpc.init(appClientId);
					}
				}

				Sys.sleep(2);
			}
		});
		#end
	}

	public static function isConnected():Bool
	{
		#if desktop
		return connected;
		#else
		return false;
		#end
	}

	public static function setPresence(presence:DiscordPresence):Void
	{
		#if desktop
		if (!running)
			return;

		pendingPresence = presence;
		if (!connected || presence == null)
			return;

		applyPresence(presence);
		#end
	}

	public static function clearPresence():Void
	{
		#if desktop
		if (!running)
			return;

		pendingPresence = null;
		if (connected)
			Discord_rpc.clearPresence();
		#end
	}

	public static function shutdown():Void
	{
		#if desktop
		if (!running)
			return;

		running = false;
		connected = false;
		Discord_rpc.shutdown();
		#end
	}

	#if desktop
	private static function applyPresence(presence:DiscordPresence):Void
	{
		Discord_rpc.updatePresence(presence);
	}

	private static function handleReady():Void
	{
		connected = true;

		if (pendingPresence != null)
			applyPresence(pendingPresence);

		if (onReady != null)
			onReady();
	}

	private static function handleDisconnected(info:String):Void
	{
		connected = false;
		if (onDisconnected != null)
			onDisconnected('Disconnected ($info)');
	}

	private static function handleError(info:String):Void
	{
		if (onError != null)
			onError('Error ($info)');
	}
	#end
}
