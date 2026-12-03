package utils;

#if desktop
import hxdiscord_rpc.Discord;
import hxdiscord_rpc.Types;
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

		final handlers:DiscordEventHandlers = new DiscordEventHandlers();
		handlers.ready = cpp.Function.fromStaticFunction(handleReady);
		handlers.disconnected = cpp.Function.fromStaticFunction(handleDisconnected);
		handlers.errored = cpp.Function.fromStaticFunction(handleError);

		Discord.Initialize(appClientId, cpp.RawPointer.addressOf(handlers), true, null);

		Thread.create(function():Void
		{
			while (running)
			{
				#if DISCORD_DISABLE_IO_THREAD
				Discord.UpdateConnection();
				#end

				Discord.RunCallbacks();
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
			Discord.ClearPresence();
		#end
	}

	public static function shutdown():Void
	{
		#if desktop
		if (!running)
			return;

		running = false;
		connected = false;
		Discord.Shutdown();
		#end
	}

	#if desktop
	private static function applyPresence(presence:DiscordPresence):Void
	{
		final rpc:DiscordRichPresence = new DiscordRichPresence();

		if (presence.type != null)
			rpc.type = presence.type;
		if (presence.details != null)
		{
			var v:String = presence.details;
			rpc.details = v;
		}
		if (presence.state != null)
		{
			var v:String = presence.state;
			rpc.state = v;
		}
		if (presence.startTimestamp != null)
			rpc.startTimestamp = Math.round(presence.startTimestamp);
		if (presence.endTimestamp != null)
			rpc.endTimestamp = Math.round(presence.endTimestamp);
		if (presence.largeImageKey != null)
		{
			var v:String = presence.largeImageKey;
			rpc.largeImageKey = v;
		}
		if (presence.largeImageText != null)
		{
			var v:String = presence.largeImageText;
			rpc.largeImageText = v;
		}
		if (presence.smallImageKey != null)
		{
			var v:String = presence.smallImageKey;
			rpc.smallImageKey = v;
		}
		if (presence.smallImageText != null)
		{
			var v:String = presence.smallImageText;
			rpc.smallImageText = v;
		}
		if (presence.partyId != null)
		{
			var v:String = presence.partyId;
			rpc.partyId = v;
		}
		if (presence.partySize != null)
			rpc.partySize = presence.partySize;
		if (presence.partyMax != null)
			rpc.partyMax = presence.partyMax;
		if (presence.joinSecret != null)
		{
			var v:String = presence.joinSecret;
			rpc.joinSecret = v;
		}
		if (presence.spectateSecret != null)
		{
			var v:String = presence.spectateSecret;
			rpc.spectateSecret = v;
		}
		if (presence.matchSecret != null)
		{
			var v:String = presence.matchSecret;
			rpc.matchSecret = v;
		}
		if (presence.instance != null)
			rpc.instance = presence.instance;

		if (presence.buttons != null && presence.buttons.length > 0)
		{
			var maxBtns = presence.buttons.length > 2 ? 2 : presence.buttons.length;
			for (i in 0...maxBtns)
			{
				final btn:hxdiscord_rpc.Types.DiscordButton = new hxdiscord_rpc.Types.DiscordButton();
				var lbl:String = presence.buttons[i].label;
				var url:String = presence.buttons[i].url;
				btn.label = lbl;
				btn.url = url;
				rpc.buttons[i] = btn;
			}
		}

		Discord.UpdatePresence(cpp.RawPointer.addressOf(rpc));
	}

	private static function handleReady(request:cpp.RawConstPointer<DiscordUser>):Void
	{
		connected = true;

		if (pendingPresence != null)
			applyPresence(pendingPresence);

		if (onReady != null)
			onReady();
	}

	private static function handleDisconnected(errorCode:Int, message:cpp.ConstCharStar):Void
	{
		connected = false;
		if (onDisconnected != null)
			onDisconnected('Disconnected ($errorCode: $message)');
	}

	private static function handleError(errorCode:Int, message:cpp.ConstCharStar):Void
	{
		if (onError != null)
			onError('Error ($errorCode: $message)');
	}
	#end
}
