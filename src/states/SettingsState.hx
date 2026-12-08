package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;
import utils.GameData;
import utils.TranslationService;

class SettingsState extends FlxState
{
	private static final FPS_STEPS:Array<Int> = [30, 60, 75, 90, 120, 144, 240, 280];

	private var spoilersBtn:TextButton;
	private var fpsTargetBtn:TextButton;
	private var fpsCounterBtn:TextButton;
	private var resetBtn:TextButton;
	private var resetConfirm:Bool = false;
	private var _nav:MenuNav;

	override public function create():Void
	{
		super.create();

		var background = new FlxSprite();
		background.loadGraphic("assets/costumes/settings.png");
		background.screenCenter();
		add(background);

		spoilersBtn = new TextButton(0, 0, getSpoilersLabel(GameData.spoilersAllowed), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			GameData.spoilersAllowed = !GameData.spoilersAllowed;
			spoilersBtn.text = getSpoilersLabel(GameData.spoilersAllowed);
			spoilersBtn.screenCenter(FlxAxes.X);
		});
		spoilersBtn.screenCenter(FlxAxes.X);
		spoilersBtn.y = 125 - (spoilersBtn.height / 2);
		add(spoilersBtn);

		#if NEWGROUNDS_ON
		var cloudBtn = new TextButton(0, 0, TranslationService.get("settings.cloud_saves"), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			FlxG.switchState(() -> new CloudSaveState());
		});
		cloudBtn.screenCenter(FlxAxes.X);
		cloudBtn.y = 155 - (cloudBtn.height / 2);
		add(cloudBtn);
		#end

		var statsBtn = new TextButton(0, 0, TranslationService.get("settings.open_stats"), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			FlxG.switchState(() -> new StatsState());
		});
		statsBtn.screenCenter(FlxAxes.X);
		statsBtn.y = 185 - (statsBtn.height / 2);
		add(statsBtn);

		fpsTargetBtn = new TextButton(0, 0, getFpsTargetLabel(GameData.targetFps), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			GameData.targetFps = getNextFps(GameData.targetFps);
			FlxG.updateFramerate = GameData.targetFps;
			FlxG.drawFramerate = GameData.targetFps;
			fpsTargetBtn.text = getFpsTargetLabel(GameData.targetFps);
			fpsTargetBtn.screenCenter(FlxAxes.X);
		});
		fpsTargetBtn.screenCenter(FlxAxes.X);
		fpsTargetBtn.y = 215 - (fpsTargetBtn.height / 2);
		add(fpsTargetBtn);

		fpsCounterBtn = new TextButton(0, 0, getFpsCounterLabel(GameData.fpsCounter), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			GameData.fpsCounter = !GameData.fpsCounter;
			utils.FpsCounter.updateVisibility();
			fpsCounterBtn.text = getFpsCounterLabel(GameData.fpsCounter);
			fpsCounterBtn.screenCenter(FlxAxes.X);
		});
		fpsCounterBtn.screenCenter(FlxAxes.X);
		fpsCounterBtn.y = 245 - (fpsCounterBtn.height / 2);
		add(fpsCounterBtn);

		resetBtn = new TextButton(0, 0, TranslationService.get("settings.reset_data"), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			if (!resetConfirm)
			{
				resetConfirm = true;
				resetBtn.text = TranslationService.get("settings.reset_confirm");
				resetBtn.screenCenter(FlxAxes.X);
			}
			else
			{
				resetConfirm = false;
				GameData.resetSave();
				FlxG.switchState(() -> new TitleState("data-cleared"));
			}
		}, true, FlxColor.RED);
		resetBtn.defaultColor = 0xFFFF4040;
		resetBtn.color = resetBtn.defaultColor;
		resetBtn.screenCenter(FlxAxes.X);
		resetBtn.y = 285 - (resetBtn.height / 2);
		add(resetBtn);

		var langBtn = new TextButton(0, 0, TranslationService.get("settings.language"), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			FlxG.switchState(() -> new LanguageState());
		});
		langBtn.screenCenter(FlxAxes.X);
		langBtn.y = 325 - (langBtn.height / 2);
		add(langBtn);

		var backBtn = UIHelper.createBackButton(370, () -> FlxG.switchState(() -> new TitleState()));
		add(backBtn);

		_nav = new MenuNav(() -> FlxG.switchState(() -> new TitleState()));
		_nav.addButton(spoilersBtn);
		#if NEWGROUNDS_ON
		_nav.addButton(cloudBtn);
		#end
		_nav.addButton(statsBtn);
		_nav.addButton(fpsTargetBtn);
		_nav.addButton(fpsCounterBtn);
		_nav.addButton(resetBtn);
		_nav.addButton(langBtn);
		_nav.addButton(backBtn);
		_nav.setFocus(0);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (_nav != null) _nav.update(elapsed);
	}

	override public function destroy():Void
	{
		if (_nav != null) _nav.destroy();
		super.destroy();
	}

	private static function getNextFps(current:Int):Int
	{
		var idx = FPS_STEPS.indexOf(current);
		if (idx == -1 || idx >= FPS_STEPS.length - 1)
			return FPS_STEPS[0];
		return FPS_STEPS[idx + 1];
	}

	private static inline function getSpoilersLabel(allowed:Bool):String
	{
		return allowed ? TranslationService.get("settings.spoilers_on") : TranslationService.get("settings.spoilers_off");
	}

	private static inline function getFpsTargetLabel(fps:Int):String
	{
		return TranslationService.get("settings.fps_target", [fps]);
	}

	private static inline function getFpsCounterLabel(counter:Bool):String
	{
		return counter ? TranslationService.get("settings.fps_counter_on") : TranslationService.get("settings.fps_counter_off");
	}
}
