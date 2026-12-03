package states;

import flixel.FlxG;
import ui.TextButton;
import utils.DebugSettings;

private typedef DebugOption =
{
	var label:String;
	var getter:() -> Bool;
	var setter:(Bool) -> Void;
}

class DebugMenuSubState extends PopupSubState
{
	private var options:Array<DebugOption>;
	private var optionButtons:Array<TextButton> = [];

	public function new()
	{
		super("DEBUG MENU", 500, 440);
	}

	override public function create():Void
	{
		super.create();

		options = [
			{
				label: "Debug Map",
				getter: () -> DebugSettings.debugMap,
				setter: v -> DebugSettings.debugMap = v
			},
			{
				label: "Mobile HUD",
				getter: () -> DebugSettings.mobileHud,
				setter: v -> DebugSettings.mobileHud = v
			},
			{
				label: "Preview Bosses",
				getter: () -> DebugSettings.previewBosses,
				setter: v -> DebugSettings.previewBosses = v
			},
			{
				label: "Disable Progression",
				getter: () -> DebugSettings.disableProgression,
				setter: v -> DebugSettings.disableProgression = v
			},
			{
				label: "Show Hitboxes",
				getter: () -> DebugSettings.showHitboxes,
				setter: v -> {
					DebugSettings.showHitboxes = v;
					#if debug
					FlxG.debugger.drawDebug = v;
					#end
				}
			},
			{
				label: "God Mode",
				getter: () -> DebugSettings.godMode,
				setter: v -> DebugSettings.godMode = v
			},
			{
				label: "Noclip",
				getter: () -> DebugSettings.noclip,
				setter: v -> DebugSettings.noclip = v
			},
			{
				label: "Flixel Debugger",
				getter: () -> DebugSettings.showFlixelDebugger,
				setter: v -> {
					DebugSettings.showFlixelDebugger = v;
					#if debug
					FlxG.debugger.visible = v;
					#end
				}
			}
		];

		var startY:Float = boxY + 64;
		for (i in 0...options.length)
		{
			var idx:Int = i;
			var btn = addPopupButton("", startY + (i * 38), 20, () -> toggleOption(idx));
			optionButtons.push(btn);
		}

		addPopupButton("Back", startY + (options.length * 38) + 12, 20, () -> closePopup());

		refreshButtons();
		finalizePopup();
	}

	private function toggleOption(index:Int):Void
	{
		var opt = options[index];
		opt.setter(!opt.getter());
		DebugSettings.saveToSave();
		refreshButtons();
	}

	private function refreshButtons():Void
	{
		for (i in 0...options.length)
		{
			var opt = options[i];
			var stateStr:String = opt.getter() ? "[ON]" : "[OFF]";
			optionButtons[i].text = opt.label + ": " + stateStr;
		}
	}
}
