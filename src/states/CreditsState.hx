package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import ui.MenuNav;
import ui.UIHelper;

class CreditsState extends FlxState
{
	private var _nav:MenuNav;

	override public function create():Void
	{
		super.create();

		var background = new FlxSprite();
		background.loadGraphic("assets/costumes/credits.png");
		add(background);

		var backBtn = UIHelper.createBackButton(420, () -> FlxG.switchState(() -> new TitleState()));
		add(backBtn);

		_nav = new MenuNav(() -> FlxG.switchState(() -> new TitleState()));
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
}
