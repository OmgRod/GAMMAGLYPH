package objects;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxRect;
import utils.GameData;

class Soul extends FlxSprite
{
	private static inline var MOVE_SPEED:Float = 175.0;
	private static inline var FOCUS_SPEED:Float = 95.0;

	public var soulMode:String = "red";
	public var isInvulnerable:Bool = false;
	public var onDeath:Void->Void;

	private var boxBounds:FlxRect;
	private var invulnTimer:Float = 0;

	public function new(x:Float, y:Float, boxBounds:FlxRect)
	{
		super(x, y);
		this.boxBounds = boxBounds;
		setSoulMode("red");
	}

	public function setSoulMode(mode:String):Void
	{
		soulMode = mode;
		var suffix = isInvulnerable ? "-hurt" : "";
		loadGraphic('assets/costumes/soul/${soulMode}${suffix}.png');
		updateHitbox();
		setSize(frameWidth * 0.75, frameHeight * 0.75);
		centerOffsets();
	}

	public function triggerHurt(duration:Float = 2.0):Void
	{
		isInvulnerable = true;
		invulnTimer = duration;
		loadGraphic('assets/costumes/soul/${soulMode}-hurt.png');
		updateHitbox();
		setSize(frameWidth * 0.75, frameHeight * 0.75);
		centerOffsets();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (isInvulnerable)
		{
			invulnTimer -= elapsed;
			if (invulnTimer <= 0)
			{
				isInvulnerable = false;
				invulnTimer = 0;
				loadGraphic('assets/costumes/soul/${soulMode}.png');
				updateHitbox();
			}
		}

		if (!visible || !GameData.canMoveSoul)
			return;

		if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
			return;

		handleMovement(elapsed);
		clampToBattleBox();
	}

	private function handleMovement(elapsed:Float):Void
	{
		var moveX:Float = 0;
		var moveY:Float = 0;

		var left = FlxG.keys.pressed.LEFT || FlxG.keys.pressed.A;
		var right = FlxG.keys.pressed.RIGHT || FlxG.keys.pressed.D;
		var up = FlxG.keys.pressed.UP || FlxG.keys.pressed.W;
		var down = FlxG.keys.pressed.DOWN || FlxG.keys.pressed.S;

		if (left) moveX -= 1;
		if (right) moveX += 1;
		if (up) moveY -= 1;
		if (down) moveY += 1;

		var gamepad = FlxG.gamepads.lastActive;
		if (gamepad != null)
		{
			if (gamepad.pressed.DPAD_LEFT || gamepad.analog.value.LEFT_STICK_X < -0.25) left = true;
			if (gamepad.pressed.DPAD_RIGHT || gamepad.analog.value.LEFT_STICK_X > 0.25) right = true;
			if (gamepad.pressed.DPAD_UP || gamepad.analog.value.LEFT_STICK_Y < -0.25) up = true;
			if (gamepad.pressed.DPAD_DOWN || gamepad.analog.value.LEFT_STICK_Y > 0.25) down = true;
		}

		if (left) moveX -= 1;
		if (right) moveX += 1;
		if (up) moveY -= 1;
		if (down) moveY += 1;

		if (moveX != 0 && moveY != 0)
		{
			var invSqrt2 = 0.70710678;
			moveX *= invSqrt2;
			moveY *= invSqrt2;
		}

		if (moveX == 0 && moveY == 0)
		{
			var pointerX:Float = 0;
			var pointerY:Float = 0;
			var hasPointer:Bool = false;

			#if FLX_TOUCH
			for (touch in FlxG.touches.list)
			{
				if (touch.pressed)
				{
					pointerX = touch.x;
					pointerY = touch.y;
					hasPointer = true;
					break;
				}
			}
			#end

			if (!hasPointer && FlxG.mouse.pressed)
			{
				pointerX = FlxG.mouse.x;
				pointerY = FlxG.mouse.y;
				hasPointer = true;
			}

			if (hasPointer)
			{
				var soulCenterX:Float = x + (width * 0.5);
				var soulCenterY:Float = y + (height * 0.5);
				var dx:Float = pointerX - soulCenterX;
				var dy:Float = pointerY - soulCenterY;
				var dist:Float = Math.sqrt(dx * dx + dy * dy);

				if (dist > 8.0)
				{
					moveX = dx / dist;
					moveY = dy / dist;
				}
			}
		}

		if (GameData.invertControls)
		{
			moveX = -moveX;
			moveY = -moveY;
		}

		var speed = (FlxG.keys.pressed.SHIFT || FlxG.keys.pressed.X) ? FOCUS_SPEED : MOVE_SPEED;

		x += moveX * speed * elapsed;
		y += moveY * speed * elapsed;
	}

	private function clampToBattleBox():Void
	{
		if (boxBounds == null)
			return;

		if (x < boxBounds.left)
			x = boxBounds.left;
		else if (x + width > boxBounds.right)
			x = boxBounds.right - width;

		if (y < boxBounds.top)
			y = boxBounds.top;
		else if (y + height > boxBounds.bottom)
			y = boxBounds.bottom - height;
	}
}