package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import openfl.utils.Assets;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;
import utils.AchievementHelper;
import utils.DebugSettings;
import utils.GameData;
import utils.TranslationService;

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
	private static final MAIN_BOSSES:Array<String> = ["king", "queen", "tenna", "jackenstein", "flowery"];
	private static final SECRET_BOSS_REQ:Map<String, String> = [
		"jevil" => "king",
		"spamton" => "queen",
		"knight" => "tenna",
		"gerson" => "jackenstein",
		"pink" => "flowery"
	];

	private static final ITEMS_PER_PAGE:Int = 12;

	private var _nav:MenuNav;
	private var _pageGroup:FlxGroup;
	private var _currentPage:Int = 0;

	override public function create():Void
	{
		super.create();

		var bg = new FlxSprite();
		bg.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		add(bg);

		var title = new FlxText(0, 14, FlxG.width, TranslationService.get("achievements.title"), 32);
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

		var counter = new FlxText(0, 50, FlxG.width, TranslationService.get("achievements.counter", [unlockedCount, ORDERED_IDS.length]), 14);
		counter.color = FlxColor.WHITE;
		counter.alignment = FlxTextAlign.CENTER;
		UIHelper.stylePixelText(counter);
		add(counter);

		_pageGroup = new FlxGroup();
		add(_pageGroup);

		buildPage();
	}

	private function isBossLocked(id:String):{ locked:Bool, isSecretBoss:Bool }
	{
		if (DebugSettings.disableProgression)
			return { locked: false, isSecretBoss: false };

		var mainIdx = MAIN_BOSSES.indexOf(id);
		if (mainIdx != -1)
		{
			if (mainIdx == 0)
				return { locked: false, isSecretBoss: false };
			var prevBoss = MAIN_BOSSES[mainIdx - 1];
			return { locked: GameData.getBossWins(prevBoss) < 1, isSecretBoss: false };
		}

		if (SECRET_BOSS_REQ.exists(id))
		{
			var reqBoss = SECRET_BOSS_REQ.get(id);
			return { locked: GameData.getBossWins(reqBoss) < 3, isSecretBoss: true };
		}

		return { locked: false, isSecretBoss: false };
	}

	private function buildPage():Void
	{
		_pageGroup.clear();

		var totalPages = Math.ceil(ORDERED_IDS.length / ITEMS_PER_PAGE);
		if (totalPages < 1) totalPages = 1;
		if (_currentPage < 0) _currentPage = 0;
		if (_currentPage >= totalPages) _currentPage = totalPages - 1;

		var startIndex = _currentPage * ITEMS_PER_PAGE;
		var endIndex = Std.int(Math.min(startIndex + ITEMS_PER_PAGE, ORDERED_IDS.length));

		var startX:Float = 24;
		var startY:Float = 78;
		var colWidth:Float = 300;
		var rowHeight:Float = 53;
		var iconSize:Int = 42;

		for (i in startIndex...endIndex)
		{
			var id = ORDERED_IDS[i];
			var def = AchievementHelper.ACHIEVEMENTS.get(id);
			if (def == null)
				continue;

			var localIdx = i - startIndex;
			var col = localIdx % 2;
			var row = Std.int(localIdx / 2);
			var cellX = startX + (col * colWidth);
			var cellY = startY + (row * rowHeight);

			var unlocked = GameData.hasAchievement(id);
			var isSecret = SECRET_IDS.indexOf(id) != -1;
			var bossLock = isBossLocked(id);
			var hidden = !unlocked && (isSecret || bossLock.locked);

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

			_pageGroup.add(icon);

			var textX = cellX + iconSize + 10;
			var textW = colWidth - iconSize - 20;

			var nameStr = hidden ? "???" : TranslationService.get(def.name);
			var descStr = TranslationService.get(def.description);
			if (hidden)
			{
				if (isSecret)
					descStr = TranslationService.get("achievements.secret_desc");
				else if (bossLock.isSecretBoss)
					descStr = TranslationService.get("achievements.locked_secret_boss");
				else
					descStr = TranslationService.get("achievements.locked_boss");
			}

			var nameText = new FlxText(textX, cellY + 2, textW, nameStr, 13);
			nameText.color = unlocked ? FlxColor.YELLOW : 0xFF888888;
			UIHelper.stylePixelText(nameText);
			_pageGroup.add(nameText);

			var descText = new FlxText(textX, cellY + 18, textW, descStr, 11);
			descText.color = unlocked ? FlxColor.WHITE : 0xFF666666;
			UIHelper.stylePixelText(descText);
			_pageGroup.add(descText);
		}

		_nav = new MenuNav(() -> FlxG.switchState(() -> new TitleState()));

		if (totalPages > 1)
		{
			var prevBtn = new TextButton(40, 410, TranslationService.get("achievements.prev"), 16, UIHelper.FONT, () -> {
				_currentPage = (_currentPage - 1 + totalPages) % totalPages;
				buildPage();
			});
			_pageGroup.add(prevBtn);
			_nav.addButton(prevBtn);
		}

		var backBtn = UIHelper.createBackButton(410, () -> FlxG.switchState(() -> new TitleState()));
		_pageGroup.add(backBtn);
		_nav.addButton(backBtn);

		if (totalPages > 1)
		{
			var nextBtn = new TextButton(FlxG.width - 150, 410, TranslationService.get("achievements.next"), 16, UIHelper.FONT, () -> {
				_currentPage = (_currentPage + 1) % totalPages;
				buildPage();
			});
			_pageGroup.add(nextBtn);
			_nav.addButton(nextBtn);

			var pageText = new FlxText(0, 452, FlxG.width, TranslationService.get("achievements.page", [_currentPage + 1, totalPages]), 12);
			pageText.color = 0xFFAAAAAA;
			pageText.alignment = FlxTextAlign.CENTER;
			UIHelper.stylePixelText(pageText);
			_pageGroup.add(pageText);
		}

		_nav.setFocus(0);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (_nav != null)
			_nav.update(elapsed);
	}
}
