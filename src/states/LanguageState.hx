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
import utils.GameData;
import utils.TranslationService;

typedef LanguageOption = {
	var code:String;
	var label:String;
}

class LanguageState extends FlxState
{
	private static final ITEMS_PER_PAGE:Int = 6;
	private static final LANGUAGE_NAMES:Map<String, String> = [
		"ar" => "العربية",
		"en" => "English (UK)",
		"en-US" => "English (US)",
		"es" => "Español",
		"fr" => "Français",
		"hi" => "हिन्दी",
		"id" => "Bahasa Indonesia",
		"pt" => "Português",
		"ur" => "اردو",
		"zh" => "中文",
	];

	private var _languages:Array<LanguageOption> = [];
	private var _nav:MenuNav;
	private var _pageGroup:FlxGroup;
	private var _currentPage:Int = 0;

	override public function create():Void
	{
		super.create();

		_languages = discoverLanguages();

		var bg = new FlxSprite();
		bg.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		add(bg);

		var title = UIHelper.createTitle(TranslationService.get("language.title"));
		add(title);

		_pageGroup = new FlxGroup();
		add(_pageGroup);

		buildPage();
	}

	private function discoverLanguages():Array<LanguageOption>
	{
		var found:Array<LanguageOption> = [];
		var prefix = "assets/locales/";
		var suffix = ".json";

		for (assetPath in Assets.list())
		{
			if (StringTools.startsWith(assetPath, prefix) && StringTools.endsWith(assetPath, suffix))
			{
				var code = assetPath.substr(prefix.length, assetPath.length - prefix.length - suffix.length);
				if (code == "" || code.indexOf("/") != -1)
					continue;
				var label = LANGUAGE_NAMES.exists(code) ? LANGUAGE_NAMES.get(code) : code;
				found.push({ code: code, label: label });
			}
		}

		if (found.length == 0)
			found.push({ code: "en-US", label: "English (US)" });

		found.sort((a, b) -> Reflect.compare(a.label.toLowerCase(), b.label.toLowerCase()));

		return found;
	}

	private function buildPage():Void
	{
		_pageGroup.clear();

		var totalPages = Math.ceil(_languages.length / ITEMS_PER_PAGE);
		if (totalPages < 1) totalPages = 1;
		if (_currentPage < 0) _currentPage = 0;
		if (_currentPage >= totalPages) _currentPage = totalPages - 1;

		var startIndex = _currentPage * ITEMS_PER_PAGE;
		var endIndex = Std.int(Math.min(startIndex + ITEMS_PER_PAGE, _languages.length));

		_nav = new MenuNav(() -> FlxG.switchState(() -> new SettingsState()));

		var startY:Float = 110;
		var spacing:Float = 46;

		for (i in startIndex...endIndex)
		{
			var lang = _languages[i];
			var localIdx = i - startIndex;
			var isSelected = (GameData.lang == lang.code);
			var label = isSelected ? '> ${lang.label} <' : lang.label;

			var btn = new TextButton(0, startY + (localIdx * spacing), label, 20, UIHelper.FONT, () -> {
				UIHelper.playSelect();
				GameData.lang = lang.code;
				TranslationService.load(lang.code);
				FlxG.switchState(() -> new LanguageState());
			});
			btn.screenCenter(X);
			_pageGroup.add(btn);
			_nav.addButton(btn);
		}

		var backBtn = UIHelper.createBackButton(410, () -> FlxG.switchState(() -> new SettingsState()));

		if (totalPages > 1)
		{
			var prevBtn = new TextButton(40, 0, TranslationService.get("achievements.prev"), 16, UIHelper.FONT, () -> {
				_currentPage = (_currentPage - 1 + totalPages) % totalPages;
				buildPage();
			});
			prevBtn.y = backBtn.y + (backBtn.height - prevBtn.height) * 0.5;
			_pageGroup.add(prevBtn);
			_nav.addButton(prevBtn);
		}

		_pageGroup.add(backBtn);
		_nav.addButton(backBtn);

		if (totalPages > 1)
		{
			var nextBtn = new TextButton(0, 0, TranslationService.get("achievements.next"), 16, UIHelper.FONT, () -> {
				_currentPage = (_currentPage + 1) % totalPages;
				buildPage();
			});
			nextBtn.x = FlxG.width - 40 - nextBtn.width;
			nextBtn.y = backBtn.y + (backBtn.height - nextBtn.height) * 0.5;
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
