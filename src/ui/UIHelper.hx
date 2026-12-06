package ui;

import flixel.FlxG;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import utils.TranslationService;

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
		var btn = new TextButton(0, 0, TranslationService.get("ui.back"), size, FONT, () -> {
			playSelect();
			if (onClick != null)
			{
				onClick();
			}
		});
		btn.screenCenter(FlxAxes.X);
		btn.y = y - (btn.height * 0.5);
		return btn;
	}

	public static function createTitle(text:String, y:Float = 18, size:Int = 32):FlxText
	{
		var title = new FlxText(0, y, FlxG.width, text, size);
		stylePixelText(title);
		title.color = FlxColor.YELLOW;
		title.alignment = CENTER;
		return title;
	}

	public static function stylePixelText(txt:FlxText):Void
	{
		txt.font = FONT;
		txt.antialiasing = false;
		txt.pixelPerfectRender = true;
		txt.pixelPerfectPosition = true;
		if (txt.textField != null)
		{
			txt.textField.antiAliasType = openfl.text.AntiAliasType.ADVANCED;
			txt.textField.sharpness = 400;
			if (txt.size <= 14)
			{
				var fmt = txt.textField.defaultTextFormat;
				if (fmt != null)
				{
					fmt.letterSpacing = 1;
					txt.textField.defaultTextFormat = fmt;
					if (txt.text != null && txt.text.length > 0)
						txt.textField.setTextFormat(fmt);
				}
			}
		}
	}
}
