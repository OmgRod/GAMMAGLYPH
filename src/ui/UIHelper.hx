package ui;

import flixel.FlxG;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.util.FlxAxes;

class UIHelper
{
	public static inline var FONT:String = "assets/fonts/determination.ttf";
	public static inline var SELECT_SOUND:String = "assets/sounds/select.ogg";

	public static function playSelect():FlxSound
	{
		var sfx = FlxG.sound.play(SELECT_SOUND);
		if (sfx != null)
		{
			sfx.persist = true;
		}
		return sfx;
	}

	public static function createBackButton(y:Float = 410, ?onClick:() -> Void, size:Int = 18):TextButton
	{
		var btn = new TextButton(0, 0, "Back", size, FONT, () -> {
			playSelect();
			if (onClick != null)
			{
				onClick();
			}
		});
		btn.hitPaddingX = 35;
		btn.hitPaddingY = 18;
		btn.screenCenter(FlxAxes.X);
		btn.y = y - (btn.height * 0.5);
		return btn;
	}

	public static function stylePixelText(txt:FlxText):Void
	{
		txt.font = FONT;
		txt.antialiasing = false;
		if (txt.textField != null)
		{
			txt.textField.antiAliasType = openfl.text.AntiAliasType.NORMAL;
			txt.textField.sharpness = 400;
		}
	}
}
