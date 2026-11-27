package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import ui.TextButton;

class CreditsState extends FlxState
{
	private var background:FlxSprite;
	private var backBtn:TextButton;

	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";

	override public function create():Void
	{
		super.create();

		background = new FlxSprite();
		background.loadGraphic("assets/costumes/credits.png");
		add(background);

		backBtn = new TextButton(0, 0, "Back", 16, FONT_MAIN, () -> {
			var sfx = FlxG.sound.play("assets/sounds/select.ogg");
            sfx.persist = true;
			FlxG.switchState(() -> new TitleState());
		});
		backBtn.screenCenter(X);
		backBtn.y = 440 - (backBtn.height / 2);
		add(backBtn);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
	}
}