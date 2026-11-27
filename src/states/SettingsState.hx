package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import ui.TextButton;

class SettingsState extends FlxState
{
	private var background:FlxSprite;
	private var spoilersBtn:TextButton;
	private var statsBtn:TextButton;
	private var resetBtn:TextButton;
	private var backBtn:TextButton;

	private var resetConfirm:Bool = false;

	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";

	override public function create():Void
	{
		super.create();

		background = new FlxSprite();
		background.loadGraphic("assets/costumes/settings.png");
        background.screenCenter();
		add(background);

		var spoilersAllowed:Bool = FlxG.save.data.spoilersAllowed != null ? FlxG.save.data.spoilersAllowed : false;
		spoilersBtn = new TextButton(0, 0, getSpoilersLabel(spoilersAllowed), 16, FONT_MAIN, () -> {
			playSelect();
			var current:Bool = FlxG.save.data.spoilersAllowed != null ? FlxG.save.data.spoilersAllowed : false;
			var next:Bool = !current;
			FlxG.save.data.spoilersAllowed = next;
			FlxG.save.flush();

			spoilersBtn.text = getSpoilersLabel(next);
			spoilersBtn.screenCenter(FlxAxes.X);
		});
		spoilersBtn.screenCenter(FlxAxes.X);
		spoilersBtn.y = 170 - (spoilersBtn.height / 2);
		add(spoilersBtn);

		statsBtn = new TextButton(0, 0, "Open Stats Menu", 16, FONT_MAIN, () -> {
			playSelect();
			FlxG.switchState(() -> new StatsState());
		});
		statsBtn.screenCenter(FlxAxes.X);
		statsBtn.y = 240 - (statsBtn.height / 2);
		add(statsBtn);

		resetBtn = new TextButton(0, 0, "Reset Player Data", 16, FONT_MAIN, () -> {
			playSelect();
			if (!resetConfirm)
			{
				resetConfirm = true;
				resetBtn.text = "Are you sure?";
				resetBtn.screenCenter(FlxAxes.X);
			}
			else
			{
				resetConfirm = false;
				resetPlayerData();
				// TODO: Trigger "data-cleared" dialogue in TitleState
				FlxG.switchState(() -> new TitleState());
			}
		}, true, FlxColor.RED);
        resetBtn.defaultColor = 0xFFFF4040;
        resetBtn.color = resetBtn.defaultColor;
		resetBtn.screenCenter(FlxAxes.X);
		resetBtn.y = 275 - (resetBtn.height / 2);
		add(resetBtn);

		backBtn = new TextButton(0, 0, "Back", 16, FONT_MAIN, () -> {
			playSelect();
			FlxG.switchState(() -> new TitleState());
		});
		backBtn.screenCenter(FlxAxes.X);
		backBtn.y = 340 - (backBtn.height / 2);
		add(backBtn);
	}

	private function getSpoilersLabel(allowed:Bool):String
	{
		return allowed ? "SPOILERS: On" : "SPOILERS: Off";
	}

	private function playSelect():Void
	{
		var sfx = FlxG.sound.play("assets/sounds/select.ogg");
		sfx.persist = true;
	}

	private function resetPlayerData():Void
	{
		FlxG.save.erase();
		FlxG.save.bind("GammaglyphSave", "omgrod");
		FlxG.save.data.launches = 1;
		FlxG.save.data.wins = 0;
		FlxG.save.data.spoilersAllowed = false;
		FlxG.save.data.lastPlayerHealth = 0;
		FlxG.save.data.lastEnemyHealth = 0;
		FlxG.save.flush();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
	}
}