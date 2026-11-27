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

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!enabled)
		{
			color = 0xFF777777;
			isPressed = false;
			return;
		}

		var hovered:Bool = Cursor.overlaps(this);

        if (hovered)
        {
            if (Cursor.justPressed)
            {
                isPressed = true;
            }

            color = (isPressed && Cursor.pressed) ? pressedColor : hoverColor;

            if (isPressed && Cursor.justReleased)
            {
                isPressed = false;
                if (onClick != null)
                {
                    onClick();
                }
            }
        }
        else
        {
            color = defaultColor;
        }

        if (Cursor.justReleased)
        {
            isPressed = false;
        }
	}
}