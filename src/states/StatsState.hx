package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import ui.MenuNav;
import ui.UIHelper;
import utils.GameData;

class StatsState extends FlxState
{
	private var _nav:MenuNav;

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

		var backBtn = UIHelper.createBackButton(410, () -> FlxG.switchState(() -> new SettingsState()));
		add(backBtn);

		_nav = new MenuNav(() -> FlxG.switchState(() -> new SettingsState()));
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
