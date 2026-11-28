package ui;

import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import utils.Cursor;

class BossButton extends FlxGroup
{
	public var onClick:() -> Void;
	public var defaultColor:FlxColor = FlxColor.WHITE;
	public var hoverColor:FlxColor = 0xFFFFFF00;
	public var pressedColor:FlxColor = 0xFF999900;

	private var icon:FlxSprite;
	private var label:FlxText;
	private var hitbox:FlxRect;
	private var isPressed:Bool = false;

	public function new(
		centerX:Float,
		labelY:Float,
		iconPath:String,
		text:String,
		fontPath:String,
		?onClick:() -> Void
	)
	{
		super();

		this.onClick = onClick;

		label = new FlxText(centerX - 52, labelY, 104, text, 16);
		label.font = fontPath;
		label.color = defaultColor;
		label.alignment = FlxTextAlign.CENTER;
		label.wordWrap = true;
		label.antialiasing = false;
		label.textField.antiAliasType = openfl.text.AntiAliasType.NORMAL;
		label.textField.sharpness = 400;
		add(label);

		icon = new FlxSprite();
		icon.loadGraphic(iconPath);
		icon.x = centerX - (icon.width / 2);
		icon.y = labelY - 6 - icon.height;
		add(icon);

		var left:Float = Math.min(icon.x, label.x);
		var top:Float = icon.y;
		var right:Float = Math.max(icon.x + icon.width, label.x + label.width);
		var bottom:Float = label.y + label.height;

		hitbox = new FlxRect(left, top, right - left, bottom - top);
	}

	public function getCenterX():Float { return hitbox.x + hitbox.width  * 0.5; }
	public function getCenterY():Float { return hitbox.y + hitbox.height * 0.5; }

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		var hovered:Bool = hitbox.containsPoint(FlxPoint.weak(Cursor.x, Cursor.y));

		if (hovered)
		{
			if (Cursor.justPressed)
			{
				isPressed = true;
			}

			label.color = (isPressed && Cursor.pressed) ? pressedColor : hoverColor;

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
			label.color = defaultColor;
		}

		if (Cursor.justReleased)
		{
			isPressed = false;
		}
	}
}