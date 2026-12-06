package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import ui.MenuNav;
import ui.UIHelper;
import utils.TranslationService;

class CreditsState extends FlxState
{
	private var _nav:MenuNav;

	override public function create():Void
	{
		super.create();
		bgColor = FlxColor.BLACK;

		var title = UIHelper.createTitle(TranslationService.get("credits.title"));
		add(title);

		addCenteredLine(TranslationService.get("credits.font"), 92, 16, FlxColor.WHITE);

		addCenteredLine(
			TranslationService.get("credits.music"),
			138, 16, FlxColor.WHITE
		);

		addCenteredLine(TranslationService.get("credits.assets"), 242, 16, FlxColor.WHITE);

		addCenteredLine(TranslationService.get("credits.jam"), 286, 16, FlxColor.WHITE);

		var disclaimer = new FlxText(16, 344, FlxG.width - 32,
			TranslationService.get("title.disclaimer"),
			12
		);
		UIHelper.stylePixelText(disclaimer);
		disclaimer.color = 0xFFB0B0B0;
		add(disclaimer);

		var backBtn = UIHelper.createBackButton(435, () -> FlxG.switchState(() -> new TitleState()));
		add(backBtn);

		_nav = new MenuNav(() -> FlxG.switchState(() -> new TitleState()));
		_nav.addButton(backBtn);
		_nav.setFocus(0);
	}

	private function addCenteredLine(text:String, y:Float, size:Int, color:FlxColor):FlxText
	{
		var txt = new FlxText(0, y, FlxG.width, text, size);
		UIHelper.stylePixelText(txt);
		txt.color = color;
		txt.alignment = CENTER;
		add(txt);
		return txt;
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
}
