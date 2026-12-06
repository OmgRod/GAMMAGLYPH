package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import ui.MenuNav;
import ui.UIHelper;
import utils.GameData;
import utils.TranslationService;

class StatsState extends FlxState
{
	private var _nav:MenuNav;

	override public function create():Void
	{
		super.create();

		var background = new FlxSprite();
		background.loadGraphic("assets/costumes/stats.png");
		add(background);

		var launchMsg = (GameData.launches == 1)
			? TranslationService.get("stats.launches_one")
			: TranslationService.get("stats.launches_many", [GameData.launches]);
		var lines = [
			launchMsg,
			TranslationService.get("stats.fights_won", [GameData.wins]),
			TranslationService.get("stats.spoilers", [
				GameData.spoilersAllowed ? TranslationService.get("common.yes") : TranslationService.get("common.no")
			]),
			TranslationService.get("stats.last_player_hp", [GameData.lastPlayerHealth]),
			TranslationService.get("stats.last_enemy_hp", [GameData.lastEnemyHealth])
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
