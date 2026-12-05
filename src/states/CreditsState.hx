package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import ui.MenuNav;
import ui.UIHelper;

class CreditsState extends FlxState
{
	private var _nav:MenuNav;

	override public function create():Void
	{
		super.create();
		bgColor = FlxColor.BLACK;

		var title = UIHelper.createTitle("CREDITS");
		add(title);

		addCenteredLine("Determination font by Lucca Cedro", 92, 16, FlxColor.WHITE);

		addCenteredLine(
			"'Before the Story' arranged by PlayfulPiano\n"
			+ "'Faint Glow' arranged by TheFuriousNightFury\n"
			+ "Any other music credits listed on Bandcamp!\n"
			+ "(lmk if i missed anything!)",
			138, 16, FlxColor.WHITE
		);

		addCenteredLine("Most assets taken from The Spriters Resource", 242, 16, FlxColor.WHITE);

		addCenteredLine("Made for the 'So Bad It's Good' Jam 2026", 286, 16, FlxColor.WHITE);

		var disclaimer = new FlxText(80, 344, FlxG.width - 160,
			"GAMMAGLYPH is a game by OmgRod and is not affiliated with, endorsed by, or associated with\n"
			+ "DELTARUNE by Toby Fox.\n\n"
			+ "Also watch out for spoilers!",
			12
		);
		UIHelper.stylePixelText(disclaimer);
		disclaimer.color = 0xFFB0B0B0;
		add(disclaimer);

		var backBtn = UIHelper.createBackButton(435, () -> FlxG.switchState(() -> new TitleState()));
		add(backBtn);

		_nav = new MenuNav(() -> FlxG.switchState(() -> new TitleState()));
		_nav.addButton(backBtn);
		_nav.setFocus(0);
	}

	private function addCenteredLine(text:String, y:Float, size:Int, color:FlxColor):FlxText
	{
		var txt = new FlxText(0, y, FlxG.width, text, size);
		UIHelper.stylePixelText(txt);
		txt.color = color;
		txt.alignment = CENTER;
		add(txt);
		return txt;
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
