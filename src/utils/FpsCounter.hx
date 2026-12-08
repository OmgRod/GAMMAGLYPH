package utils;

import flash.display.Sprite;
import flash.text.TextField;
import flash.text.TextFormat;
import flixel.FlxG;
import openfl.Lib;
import openfl.utils.Assets;

class FpsCounter
{
	private static inline var FONT_PATH:String = "assets/fonts/determination.ttf";
	private static var initialized:Bool = false;
	private static var fpsSprite:Sprite;
	private static var textField:TextField;
	private static var lastTime:Float = 0;
	private static var frames:Int = 0;
	private static var currentFps:Int = 0;

	public static function init():Void
	{
		if (initialized)
			return;
		initialized = true;

		fpsSprite = new Sprite();
		textField = new TextField();
		textField.x = 4;
		textField.y = 4;
		textField.width = 120;
		textField.height = 30;
		textField.selectable = false;
		textField.mouseEnabled = false;

		var fontName:String = "Arial";
		var embedFont:Bool = false;
		if (Assets.exists(FONT_PATH))
		{
			var f = Assets.getFont(FONT_PATH);
			if (f != null && f.fontName != null)
			{
				fontName = f.fontName;
				embedFont = true;
			}
		}

		var format = new TextFormat(fontName, 12, 0xFFFFFF);
		textField.embedFonts = embedFont;
		textField.defaultTextFormat = format;
		textField.text = "FPS: 30";

		fpsSprite.addChild(textField);
		Lib.current.stage.addChild(fpsSprite);

		FlxG.signals.preUpdate.add(update);
		updateVisibility();
	}

	public static function updateVisibility():Void
	{
		if (fpsSprite != null)
		{
			fpsSprite.visible = GameData.fpsCounter;
		}
	}

	private static function update():Void
	{
		if (!GameData.fpsCounter)
			return;

		var now = Lib.getTimer();
		frames++;
		if (now - lastTime >= 1000)
		{
			currentFps = Math.round((frames * 1000) / (now - lastTime));
			frames = 0;
			lastTime = now;
			if (textField != null)
			{
				textField.text = 'FPS: ${currentFps}';
			}
		}
	}
}
