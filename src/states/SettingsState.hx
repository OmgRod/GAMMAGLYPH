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
	private var spoilersBtn:TextButton;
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
		spoilersBtn.y = 170 - (spoilersBtn.height / 2);
		add(spoilersBtn);

		var statsBtn = new TextButton(0, 0, TranslationService.get("settings.open_stats"), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			FlxG.switchState(() -> new StatsState());
		});
		statsBtn.screenCenter(FlxAxes.X);
		statsBtn.y = 240 - (statsBtn.height / 2);
		add(statsBtn);

		#if NEWGROUNDS_ON
		var cloudBtn = new TextButton(0, 0, TranslationService.get("settings.cloud_saves"), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			FlxG.switchState(() -> new CloudSaveState());
		});
		cloudBtn.screenCenter(FlxAxes.X);
		cloudBtn.y = 205 - (cloudBtn.height / 2);
		add(cloudBtn);
		#end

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
		resetBtn.y = 275 - (resetBtn.height / 2);
		add(resetBtn);

		var langBtn = new TextButton(0, 0, TranslationService.get("settings.language"), 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			FlxG.switchState(() -> new LanguageState());
		});
		langBtn.screenCenter(FlxAxes.X);
		langBtn.y = 310 - (langBtn.height / 2);
		add(langBtn);

		var backBtn = UIHelper.createBackButton(355, () -> FlxG.switchState(() -> new TitleState()));
		add(backBtn);

		_nav = new MenuNav(() -> FlxG.switchState(() -> new TitleState()));
		_nav.addButton(spoilersBtn);
		#if NEWGROUNDS_ON
		_nav.addButton(cloudBtn);
		#end
		_nav.addButton(statsBtn);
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

	private static inline function getSpoilersLabel(allowed:Bool):String
	{
		return allowed ? TranslationService.get("settings.spoilers_on") : TranslationService.get("settings.spoilers_off");
	}
}
