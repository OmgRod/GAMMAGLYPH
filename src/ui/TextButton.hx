package ui;

import flixel.FlxG;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import utils.Cursor;

class TextButton extends FlxText
{
	public var onClick:() -> Void;
	public var enabled:Bool = true;
	public var defaultColor:FlxColor = FlxColor.WHITE;
	public var hoverColor:FlxColor;
	public var pressedColor:FlxColor;
	public var hitPaddingX:Float = 20;
	public var hitPaddingY:Float = 15;

	private var isPressed:Bool = false;

	public function new(
		x:Float,
		y:Float,
		text:String,
		size:Int = 16,
		?fontPath:String,
		?onClick:() -> Void,
		enabled:Bool = true,
		hoverColor:FlxColor = 0xFFFFFF00
	)
	{
		super(x, y, 0, text, size);

		if (fontPath != null)
		{
			this.font = fontPath;
		}

		this.antialiasing = false;
		this.textField.antiAliasType = openfl.text.AntiAliasType.NORMAL;
		this.textField.sharpness = 400;

		this.onClick = onClick;
		this.enabled = enabled;
		this.hoverColor = hoverColor;
		this.pressedColor = hoverColor.getDarkened(0.4);

		this.color = enabled ? defaultColor : 0xFF777777;
	}

	public function isHovered(toleranceX:Float = 0, toleranceY:Float = 0):Bool
	{
		var totalPadX = hitPaddingX + toleranceX;
		var totalPadY = hitPaddingY + toleranceY;

		var curX = Cursor.x;
		var curY = Cursor.y;
		if (curX >= (x - totalPadX) && curX <= (x + width + totalPadX)
			&& curY >= (y - totalPadY) && curY <= (y + height + totalPadY))
		{
			return true;
		}

		#if FLX_TOUCH
		if (FlxG.touches != null)
		{
			for (touch in FlxG.touches.list)
			{
				if (touch.x >= (x - totalPadX) && touch.x <= (x + width + totalPadX)
					&& touch.y >= (y - totalPadY) && touch.y <= (y + height + totalPadY))
				{
					return true;
				}
			}
		}
		#end

		return false;
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!enabled)
		{
			color = 0xFF777777;
			isPressed = false;
			return;
		}

		var hovered:Bool = isHovered();

		if (hovered)
		{
			if (Cursor.justPressed #if FLX_TOUCH || (FlxG.touches != null && FlxG.touches.justStarted().length > 0) #end)
			{
				isPressed = true;
			}

			color = (isPressed && (Cursor.pressed #if FLX_TOUCH || (FlxG.touches != null && FlxG.touches.list.length > 0) #end)) ? pressedColor : hoverColor;
		}
		else
		{
			color = defaultColor;
		}

		var justReleasedAny = Cursor.justReleased #if FLX_TOUCH || (FlxG.touches != null && FlxG.touches.justReleased().length > 0) #end;
		if (isPressed && justReleasedAny)
		{
			isPressed = false;
			if (isHovered(15, 15))
			{
				if (onClick != null)
				{
					onClick();
				}
			}
		}

		if (justReleasedAny)
		{
			isPressed = false;
		}
	}
}