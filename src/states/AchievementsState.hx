package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import openfl.utils.Assets;
import ui.MenuNav;
import ui.UIHelper;
import utils.AchievementHelper;
import utils.GameData;

class AchievementsState extends FlxState
{
	private static final ORDERED_IDS:Array<String> = [
		"king", "jevil",
		"queen", "spamton",
		"tenna", "knight",
		"jackenstein", "gerson",
		"flowery", "pink",
		"dog", "hitbox"
	];

	private static final SECRET_IDS:Array<String> = ["dog", "hitbox"];

	private var _nav:MenuNav;

	override public function create():Void
	{
		super.create();

		var bg = new FlxSprite();
		bg.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		add(bg);

		var title = new FlxText(0, 14, FlxG.width, "ACHIEVEMENTS", 32);
		title.color = FlxColor.YELLOW;
		title.alignment = FlxTextAlign.CENTER;
		UIHelper.stylePixelText(title);
		add(title);

		var unlockedCount:Int = 0;
		for (id in ORDERED_IDS)
		{
			if (GameData.hasAchievement(id))
				unlockedCount++;
		}

		var counter = new FlxText(0, 50, FlxG.width, 'Unlocked: $unlockedCount / ${ORDERED_IDS.length}', 14);
		counter.color = FlxColor.WHITE;
		counter.alignment = FlxTextAlign.CENTER;
		UIHelper.stylePixelText(counter);
		add(counter);

		var startX:Float = 24;
		var startY:Float = 78;
		var colWidth:Float = 300;
		var rowHeight:Float = 53;
		var iconSize:Int = 42;

		for (i in 0...ORDERED_IDS.length)
		{
			var id = ORDERED_IDS[i];
			var def = AchievementHelper.ACHIEVEMENTS.get(id);
			if (def == null)
				continue;

			var col = i % 2;
			var row = Std.int(i / 2);
			var cellX = startX + (col * colWidth);
			var cellY = startY + (row * rowHeight);

			var unlocked = GameData.hasAchievement(id);
			var isSecret = SECRET_IDS.indexOf(id) != -1;
			var hidden = isSecret && !unlocked;

			var icon = new FlxSprite(cellX, cellY);
			var iconPath = hidden ? "assets/medals/unknown.png" : 'assets/medals/$id.png';
			if (Assets.exists(iconPath))
			{
				icon.loadGraphic(iconPath);
				icon.setGraphicSize(iconSize, iconSize);
				icon.updateHitbox();
			}
			else
			{
				icon.makeGraphic(iconSize, iconSize, 0xFF333333);
			}

			if (!unlocked)
				icon.color = hidden ? 0xFF666666 : 0xFF444444;

			add(icon);

			var textX = cellX + iconSize + 10;
			var textW = colWidth - iconSize - 20;

			var nameStr = hidden ? "???" : def.name;
			var descStr = hidden ? "Secret achievement" : def.description;

			var nameText = new FlxText(textX, cellY + 2, textW, nameStr, 13);
			nameText.color = unlocked ? FlxColor.YELLOW : 0xFF888888;
			UIHelper.stylePixelText(nameText);
			add(nameText);

			var descText = new FlxText(textX, cellY + 18, textW, descStr, 11);
			descText.color = unlocked ? FlxColor.WHITE : 0xFF666666;
			UIHelper.stylePixelText(descText);
			add(descText);
		}

		var backBtn = UIHelper.createBackButton(410, () -> FlxG.switchState(() -> new TitleState()));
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
