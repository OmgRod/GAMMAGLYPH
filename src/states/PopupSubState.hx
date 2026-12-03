package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxSubState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;

class PopupSubState extends FlxSubState
{
	public static inline var FONT_DETERMINATION:String = "assets/fonts/determination.ttf";

	private var boxX:Float = 0;
	private var boxY:Float = 0;
	private var boxWidth:Int;
	private var boxHeight:Int;
	private var popupTitle:String;
	private var nav:MenuNav;

	public function new(title:String, width:Int = 480, height:Int = 420)
	{
		super(0xAA000000);
		this.popupTitle = title;
		this.boxWidth = width;
		this.boxHeight = height;
	}

	override public function create():Void
	{
		super.create();

		boxX = (FlxG.width - boxWidth) / 2;
		boxY = (FlxG.height - boxHeight) / 2;

		var border = new FlxSprite(boxX - 4, boxY - 4);
		border.makeGraphic(boxWidth + 8, boxHeight + 8, FlxColor.WHITE);
		border.scrollFactor.set(0, 0);
		add(border);

		var bg = new FlxSprite(boxX, boxY);
		bg.makeGraphic(boxWidth, boxHeight, FlxColor.BLACK);
		bg.scrollFactor.set(0, 0);
		add(bg);

		var titleText = new FlxText(boxX, boxY + 16, boxWidth, popupTitle, 26);
		titleText.font = FONT_DETERMINATION;
		titleText.color = FlxColor.YELLOW;
		titleText.alignment = CENTER;
		titleText.setBorderStyle(SHADOW, FlxColor.BLACK, 2);
		titleText.scrollFactor.set(0, 0);
		add(titleText);

		nav = new MenuNav(() -> closePopup());
	}

	private function addPopupButton(label:String, y:Float, size:Int = 20, onClick:() -> Void):TextButton
	{
		var btn = new TextButton(boxX + 32, y, label, size, FONT_DETERMINATION, () -> {
			UIHelper.playSelect();
			onClick();
		});
		btn.scrollFactor.set(0, 0);
		add(btn);
		nav.addButton(btn);
		return btn;
	}

	private function finalizePopup():Void
	{
		nav.setFocus(0);
	}

	private function closePopup():Void
	{
		close();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		nav.update(elapsed);
	}
}
