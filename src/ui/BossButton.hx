package ui;

import flixel.FlxG;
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
		?onClick:() -> Void,
		buttonScale:Float = 0.85,
		locked:Bool = false
	)
	{
		super();

		this.onClick = onClick;

		if (locked)
		{
			defaultColor = 0xFF666666;
			hoverColor = 0xFFAAAAAA;
			pressedColor = 0xFF555555;
		}

		var labelWidth:Float = 120 * buttonScale;
		var labelSize:Int = Math.round(16 * buttonScale);
		var gap:Float = 6 * buttonScale;

		label = new FlxText(centerX - (labelWidth * 0.5), labelY, labelWidth, text, labelSize);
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
		if (locked)
			icon.setColorTransform(0, 0, 0, 1, 0x55, 0x55, 0x55, 0);
		icon.scale.set(buttonScale, buttonScale);
		icon.updateHitbox();
		icon.x = centerX - (icon.width * 0.5);
		icon.y = labelY - gap - icon.height;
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

		if (DialogueBox.isAnyOpen || (DialogueBox.closedTicks >= 0 && FlxG.game.ticks - DialogueBox.closedTicks <= 1))
		{
			label.color = defaultColor;
			isPressed = false;
			return;
		}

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