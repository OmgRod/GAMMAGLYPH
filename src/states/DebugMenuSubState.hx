package states;

import flixel.FlxG;
import ui.TextButton;
import utils.DebugSettings;
import utils.TranslationService;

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
		super(TranslationService.get("debug.title"), 500, 440);
	}

	override public function create():Void
	{
		super.create();

		options = [
			{
				label: TranslationService.get("debug.debug_map"),
				getter: () -> DebugSettings.debugMap,
				setter: v -> DebugSettings.debugMap = v
			},
			{
				label: TranslationService.get("debug.mobile_hud"),
				getter: () -> DebugSettings.mobileHud,
				setter: v -> DebugSettings.mobileHud = v
			},
			{
				label: TranslationService.get("debug.preview_bosses"),
				getter: () -> DebugSettings.previewBosses,
				setter: v -> DebugSettings.previewBosses = v
			},
			{
				label: TranslationService.get("debug.disable_progression"),
				getter: () -> DebugSettings.disableProgression,
				setter: v -> DebugSettings.disableProgression = v
			},
			{
				label: TranslationService.get("debug.show_hitboxes"),
				getter: () -> DebugSettings.showHitboxes,
				setter: v -> {
					DebugSettings.showHitboxes = v;
					#if debug
					FlxG.debugger.drawDebug = v;
					#end
				}
			},
			{
				label: TranslationService.get("debug.god_mode"),
				getter: () -> DebugSettings.godMode,
				setter: v -> DebugSettings.godMode = v
			},
			{
				label: TranslationService.get("debug.noclip"),
				getter: () -> DebugSettings.noclip,
				setter: v -> DebugSettings.noclip = v
			},
			{
				label: TranslationService.get("debug.flixel_debugger"),
				getter: () -> DebugSettings.showFlixelDebugger,
				setter: v -> {
					DebugSettings.showFlixelDebugger = v;
					DebugSettings.applyFlixelDebugger();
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

		addPopupButton(TranslationService.get("ui.back"), startY + (options.length * 38) + 12, 20, () -> closePopup());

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
