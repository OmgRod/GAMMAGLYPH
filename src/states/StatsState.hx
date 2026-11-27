package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import ui.UIHelper;
import utils.GameData;

class StatsState extends FlxState
{
	override public function create():Void
	{
		super.create();

		var background = new FlxSprite();
		background.loadGraphic("assets/costumes/stats.png");
		add(background);

		var launchMsg = (GameData.launches == 1) ? "This game was launched 1 time." : 'This game was launched ${GameData.launches} times.';
		var lines = [
			launchMsg,
			'Fights Won: ${GameData.wins}',
			'Spoilers Allowed: ${GameData.spoilersAllowed ? "Yes" : "No"}',
			'Final Player Health (on previous game): ${GameData.lastPlayerHealth}',
			'Final Enemy Health (on previous game): ${GameData.lastEnemyHealth}'
		];

		var statsText = new FlxText(20, 90, 600, lines.join("\n"), 16);
		statsText.color = FlxColor.WHITE;
		UIHelper.stylePixelText(statsText);
		add(statsText);

		add(UIHelper.createBackButton(410, () -> FlxG.switchState(() -> new SettingsState())));
	}
}
