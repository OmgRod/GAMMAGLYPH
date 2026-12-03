package;

import lime.system.CFFI;

class Discord_rpc
{
	public static function init(clientId:String):Void
	{
		discord_rpc_init(clientId);
	}

	public static function shutdown():Void
	{
		discord_rpc_shutdown();
	}

	public static function runCallbacks():Void
	{
		discord_rpc_run_callbacks();
	}

	public static function clearPresence():Void
	{
		discord_rpc_clear_presence();
	}

	public static function updatePresence(presence:Dynamic):Void
	{
		discord_rpc_update_presence(presence);
	}

	public static function pollEvent():String
	{
		return discord_rpc_poll_event();
	}

	private static var discord_rpc_init = CFFI.load("discord_rpc", "discord_rpc_init", 1);
	private static var discord_rpc_shutdown = CFFI.load("discord_rpc", "discord_rpc_shutdown", 0);
	private static var discord_rpc_run_callbacks = CFFI.load("discord_rpc", "discord_rpc_run_callbacks", 0);
	private static var discord_rpc_clear_presence = CFFI.load("discord_rpc", "discord_rpc_clear_presence", 0);
	private static var discord_rpc_update_presence = CFFI.load("discord_rpc", "discord_rpc_update_presence", 1);
	private static var discord_rpc_poll_event = CFFI.load("discord_rpc", "discord_rpc_poll_event", 0);
}
