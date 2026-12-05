package utils;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.input.gamepad.FlxGamepad;
import flixel.input.gamepad.FlxGamepadInputID;
import flixel.math.FlxMath;
import openfl.Lib;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.display.Sprite;
import openfl.geom.Rectangle;

class Cursor
{
	public static var speed:Float = 450;
	public static var deadzone:Float = 0.15;

	public static var x(default, null):Float = 320;
	public static var y(default, null):Float = 240;

	public static var pressed(default, null):Bool = false;
	public static var justPressed(default, null):Bool = false;
	public static var justReleased(default, null):Bool = false;
	public static var isGamepadInUse:Bool = false;

	public static var navActive:Bool = false;

	private static var initialized:Bool = false;
	private static var cursorSprite:Sprite;
	private static var lastMouseX:Float = -1;
	private static var lastMouseY:Float = -1;

	public static function init():Void
	{
		if (initialized)
			return;

		initialized = true;
		x = FlxG.width / 2;
		y = FlxG.height / 2;

		FlxG.mouse.visible = false;

		var bmpData = new BitmapData(10, 10, true, 0x00000000);
		bmpData.fillRect(new Rectangle(0, 0, 10, 10), 0xFF000000);
		bmpData.fillRect(new Rectangle(1, 1, 8, 8), 0xFFFFFFFF);
		bmpData.fillRect(new Rectangle(3, 3, 4, 4), 0xFFFF0000);

		cursorSprite = new Sprite();
		cursorSprite.addChild(new Bitmap(bmpData));
		Lib.current.stage.addChild(cursorSprite);

		#if mobile
		cursorSprite.visible = false;
		#else
		cursorSprite.visible = true;
		#end

		FlxG.signals.preUpdate.add(update);
	}

	private static function update():Void
	{
		if (FlxG.mouse.visible)
			FlxG.mouse.visible = false;

		var prevPressed:Bool = pressed;

		#if FLX_TOUCH
		var touch = (FlxG.touches != null) ? FlxG.touches.getFirst() : null;
		if (touch != null)
		{
			x = FlxMath.bound(touch.x, 0, FlxG.width - 1);
			y = FlxMath.bound(touch.y, 0, FlxG.height - 1);
		}
		else
		#end
		if (FlxG.mouse.x != lastMouseX || FlxG.mouse.y != lastMouseY)
		{
			x = FlxMath.bound(FlxG.mouse.x, 0, FlxG.width - 1);
			y = FlxMath.bound(FlxG.mouse.y, 0, FlxG.height - 1);
		}
		lastMouseX = FlxG.mouse.x;
		lastMouseY = FlxG.mouse.y;

		var pad:FlxGamepad = FlxG.gamepads.lastActive;
		var padTriggerDown:Bool = false;

		if (pad != null)
		{
			var rx:Float = pad.getXAxis(FlxGamepadInputID.RIGHT_ANALOG_STICK);
			var ry:Float = pad.getYAxis(FlxGamepadInputID.RIGHT_ANALOG_STICK);

			if (Math.abs(rx) < deadzone) rx = 0;
			if (Math.abs(ry) < deadzone) ry = 0;

			if (!navActive && (rx != 0 || ry != 0))
			{
				x = FlxMath.bound(x + rx * speed * FlxG.elapsed, 0, FlxG.width - 1);
				y = FlxMath.bound(y + ry * speed * FlxG.elapsed, 0, FlxG.height - 1);
				isGamepadInUse = true;
			}

			padTriggerDown = pad.getAxis(FlxGamepadInputID.RIGHT_TRIGGER) > 0.5
				|| pad.pressed.RIGHT_TRIGGER;

			if (padTriggerDown || pad.anyInput())
			{
				isGamepadInUse = true;
			}
		}

		var touchActive:Bool = false;
		#if FLX_TOUCH
		if (FlxG.touches != null && FlxG.touches.list.length > 0)
		{
			touchActive = true;
			isGamepadInUse = false;
		}
		#end

		#if mobile
		cursorSprite.visible = isGamepadInUse && !navActive;
		#else
		cursorSprite.visible = !navActive;
		#end

		pressed = FlxG.mouse.pressed || padTriggerDown || touchActive;
		justPressed = pressed && !prevPressed;
		justReleased = !pressed && prevPressed;

		cursorSprite.x = x * FlxG.scaleMode.scale.x + FlxG.scaleMode.offset.x;
		cursorSprite.y = y * FlxG.scaleMode.scale.y + FlxG.scaleMode.offset.y;
		cursorSprite.scaleX = FlxG.scaleMode.scale.x;
		cursorSprite.scaleY = FlxG.scaleMode.scale.y;
	}

	public static function overlaps(obj:FlxObject):Bool
	{
		if (obj == null || !obj.visible)
			return false;

		var cx = x + 5;
		var cy = y + 5;
		return cx >= obj.x && cx <= (obj.x + obj.width) && cy >= obj.y && cy <= (obj.y + obj.height);
	}

	public static function warpTo(gx:Float, gy:Float):Void
	{
		x = FlxMath.bound(gx, 0, FlxG.width  - 1);
		y = FlxMath.bound(gy, 0, FlxG.height - 1);
		lastMouseX = FlxG.mouse.x;
		lastMouseY = FlxG.mouse.y;
		cursorSprite.x = x * FlxG.scaleMode.scale.x + FlxG.scaleMode.offset.x;
		cursorSprite.y = y * FlxG.scaleMode.scale.y + FlxG.scaleMode.offset.y;
	}
}