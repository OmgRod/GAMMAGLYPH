package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import ui.TextButton;
import utils.GameData;

class StatsState extends FlxState
{
	private var background:FlxSprite;
	private var statsText:FlxText;
	private var backBtn:TextButton;

	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";

	override public function create():Void
	{
		super.create();

		background = new FlxSprite();
		background.loadGraphic("assets/costumes/stats.png");
		add(background);

		createStatsText();

		backBtn = new TextButton(0, 0, "Back", 16, FONT_MAIN, () -> {
			var sfx = FlxG.sound.play("assets/sounds/select.ogg");
			sfx.persist = true;
			FlxG.switchState(() -> new SettingsState());
		});
		backBtn.screenCenter(FlxAxes.X);
		backBtn.y = 440 - (backBtn.height / 2);
		add(backBtn);
	}

	private function createStatsText():Void
	{
		var launches:Int = FlxG.save.data.launches != null ? FlxG.save.data.launches : 0;
		var wins:Int = FlxG.save.data.wins != null ? FlxG.save.data.wins : 0;
		var spoilersAllowed:Bool = FlxG.save.data.spoilersAllowed != null ? FlxG.save.data.spoilersAllowed : false;

		var lines:Array<String> = [];

		if (launches == 1)
		{
			lines.push("This game was launched 1 time.");
		}
		else
		{
			lines.push('This game was launched $launches times.');
		}

		lines.push('Fights Won: $wins');
		lines.push('Spoilers Allowed: ${spoilersAllowed ? "Yes" : "No"}');
		lines.push('Final Player Health (on previous game): ${GameData.lastPlayerHealth}');
		lines.push('Final Enemy Health (on previous game): ${GameData.lastEnemyHealth}');

		statsText = new FlxText(20, 90, 600, lines.join("\n"), 16);
		statsText.font = FONT_MAIN;
		statsText.color = FlxColor.WHITE;
		statsText.alignment = FlxTextAlign.LEFT;
		statsText.antialiasing = false;
		statsText.textField.antiAliasType = openfl.text.AntiAliasType.NORMAL;
		statsText.textField.sharpness = 400;
		add(statsText);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
	}
}