package ui;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.input.gamepad.FlxGamepadInputID;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

enum BubbleSize
{
	TINY;
	SMALL;
	MEDIUM;
	LARGE;
}

class SpeechBubble extends FlxSpriteGroup
{
	private static inline var FONT_MAIN:String = "assets/fonts/dotumchepixel.ttf";
	private static inline var BUBBLE_SCALE:Float = 1.2;
	private static inline var AUTO_CLOSE_SEC:Float = 5.0;

	private var bg:FlxSprite;
	private var label:FlxText;
	private var lifeTimer:FlxTimer;
	private var isClosing:Bool = false;

	public function new(x:Float, y:Float, size:BubbleSize, message:String)
	{
		super(x, y);

		var assetName:String = switch (size)
		{
			case TINY: "tiny";
			case SMALL: "small";
			case MEDIUM: "medium";
			case LARGE: "large";
		};

		bg = new FlxSprite(0, 0);
		bg.loadGraphic('assets/costumes/battleBubbles/${assetName}.png');
		bg.scale.set(BUBBLE_SCALE, BUBBLE_SCALE);
		bg.updateHitbox();
		add(bg);

		var padLeft:Float = 12 * BUBBLE_SCALE;
		var padRight:Float = 24 * BUBBLE_SCALE;
		var padTop:Float = 10 * BUBBLE_SCALE;
		var textWidth:Float = Math.max(40, bg.width - padLeft - padRight);

		var fontSize:Int = switch (size)
		{
			case TINY: 12;
			case SMALL | MEDIUM: 13;
			case LARGE: 14;
		};

		label = new FlxText(padLeft, padTop, textWidth, message, fontSize);
		label.font = FONT_MAIN;
		label.color = FlxColor.BLACK;
		label.alignment = LEFT;
		label.wordWrap = true;
		add(label);

		var usableHeight:Float = bg.height - (padTop * 2);
		while (label.height > usableHeight && fontSize > 6)
		{
			fontSize--;
			label.size = fontSize;
		}

		if (label.height < usableHeight)
		{
			label.y = padTop + (usableHeight - label.height) * 0.5;
		}

		lifeTimer = new FlxTimer().start(AUTO_CLOSE_SEC, function(_)
		{
			dismiss();
		});
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (isClosing || !alive || !visible)
			return;

		var keyDismiss:Bool = FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.Z;

		var padDismiss:Bool = false;
		var gamepad = FlxG.gamepads.lastActive;
		if (gamepad != null && gamepad.justPressed.B)
		{
			padDismiss = true;
		}

		var clickDismiss:Bool = FlxG.mouse.justPressed && FlxG.mouse.overlaps(bg);

		if (keyDismiss || padDismiss || clickDismiss)
		{
			dismiss();
		}
	}

	public function dismiss():Void
	{
		if (isClosing)
			return;

		isClosing = true;
		if (lifeTimer != null)
		{
			lifeTimer.cancel();
			lifeTimer = null;
		}
		kill();
	}

	override public function destroy():Void
	{
		if (lifeTimer != null)
		{
			lifeTimer.cancel();
			lifeTimer = null;
		}
		super.destroy();
	}
}