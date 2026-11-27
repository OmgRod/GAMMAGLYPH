package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import ui.UIHelper;

class CreditsState extends FlxState
{
	override public function create():Void
	{
		super.create();

		var background = new FlxSprite();
		background.loadGraphic("assets/costumes/credits.png");
		add(background);

		add(UIHelper.createBackButton(420, () -> FlxG.switchState(() -> new TitleState())));
	}
}
