package utils;

import flixel.FlxG;

class DebugSettings
{
	public static var debugMap:Bool = false;
	public static var mobileHud:Bool = #if mobile true #else false #end;
	public static var previewBosses:Bool = false;
	public static var disableProgression:Bool = false;
	public static var showHitboxes:Bool = false;
	public static var godMode:Bool = false;
	public static var noclip:Bool = false;
	public static var showFlixelDebugger:Bool = false;

	public static function loadFromSave():Void
	{
		#if debug
		if (FlxG.save.data.debugSettings == null)
		{
			applyFlixelDebugger();
			saveToSave();
			return;
		}

		var d:Dynamic = FlxG.save.data.debugSettings;
		if (d.debugMap != null) debugMap = d.debugMap;
		if (d.mobileHud != null) mobileHud = d.mobileHud;
		if (d.previewBosses != null) previewBosses = d.previewBosses;
		if (d.disableProgression != null) disableProgression = d.disableProgression;
		if (d.showHitboxes != null) showHitboxes = d.showHitboxes;
		if (d.godMode != null) godMode = d.godMode;
		if (d.noclip != null) noclip = d.noclip;
		if (d.showFlixelDebugger != null) showFlixelDebugger = d.showFlixelDebugger;

		FlxG.debugger.drawDebug = showHitboxes;
		applyFlixelDebugger();
		FlxG.signals.postStateSwitch.add(function()
		{
			if (!showFlixelDebugger)
				FlxG.debugger.visible = false;
		});
		FlxG.signals.postUpdate.add(function()
		{
			if (!showFlixelDebugger && FlxG.debugger.visible)
				FlxG.debugger.visible = false;
		});
		#end
	}

	public static function applyFlixelDebugger():Void
	{
		#if debug
		FlxG.debugger.visible = showFlixelDebugger;
		FlxG.debugger.toggleKeys = [];
		#end
	}

	public static function saveToSave():Void
	{
		#if debug
		FlxG.save.data.debugSettings = {
			debugMap: debugMap,
			mobileHud: mobileHud,
			previewBosses: previewBosses,
			disableProgression: disableProgression,
			showHitboxes: showHitboxes,
			godMode: godMode,
			noclip: noclip,
			showFlixelDebugger: showFlixelDebugger
		};
		FlxG.save.flush();
		#end
	}
}
