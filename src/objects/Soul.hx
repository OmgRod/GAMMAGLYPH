package objects;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import openfl.utils.Assets;
import utils.GameData;

class Soul extends FlxSprite
{
	private static inline var MOVE_SPEED:Float = 130.0;
	private static inline var FOCUS_SPEED:Float = 130.0;
	private static inline var POINTER_DEADZONE:Float = 3.0;

	public var soulMode:String = "red";
	public var isInvulnerable:Bool = false;
	public var onDeath:Void->Void;
	public var onShoot:(spawnX:Float, spawnY:Float, isCharged:Bool)->Void;

	public var hudMoveX:Float = 0;
	public var hudMoveY:Float = 0;
	public var hudShootJustPressed:Bool  = false;
	public var hudShootPressed:Bool      = false;
	public var hudShootJustReleased:Bool = false;

	private static inline var FULL_CHARGE_TIME:Float = 0.7;
	private static inline var CHARGE_SLOWDOWN:Float = 1.0;

	public var chargeTimer:Float = 0;
	public var isCharging:Bool = false;
	public var isFullyCharged:Bool = false;

	private var shootCooldown:Float = 0;
	private var chargeFlashTimer:Float = 0;
	private var recoilOffset:Float = 0;
	private var chargeIndicators:Array<FlxSprite> = [];
	private var boxBounds:FlxRect;
	private var invulnTimer:Float = 0;

	public function new(x:Float, y:Float, boxBounds:FlxRect, ?mode:String = "red")
	{
		super(x, y);
		this.boxBounds = boxBounds;

		for (i in 0...4)
		{
			var ind = new FlxSprite();
			if (Assets.exists("assets/costumes/soul/yellow-chargeIndicator.png"))
			{
				ind.loadGraphic("assets/costumes/soul/yellow-chargeIndicator.png");
			}
			else
			{
				ind.makeGraphic(6, 6, 0xFFFFF040);
			}
			ind.visible = false;
			chargeIndicators.push(ind);
		}

		setSoulMode(mode != null ? mode : "red");
	}

	public function setSoulMode(mode:String):Void
	{
		soulMode = mode;
		if (soulMode != "yellow")
		{
			resetChargingState();
		}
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
				if (isFullyCharged && Assets.exists("assets/costumes/soul/yellow-charged.png"))
				{
					loadGraphic("assets/costumes/soul/yellow-charged.png");
				}
				else
				{
					loadGraphic('assets/costumes/soul/${soulMode}.png');
				}
				updateHitbox();
			}
		}

		if (!visible || !GameData.canMoveSoul)
			return;

		if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
			return;

		handleMovement(elapsed);
		clampToBattleBox();

		if (recoilOffset != 0)
		{
			recoilOffset = FlxMath.lerp(recoilOffset, 0, Math.min(1.0, elapsed * 18.0));
			if (Math.abs(recoilOffset) < 0.1) recoilOffset = 0;
		}

		if (!isCharging)
		{
			scale.x = FlxMath.lerp(scale.x, 1.0, Math.min(1.0, elapsed * 15.0));
			scale.y = FlxMath.lerp(scale.y, 1.0, Math.min(1.0, elapsed * 15.0));
		}

		if (soulMode == "yellow")
		{
			handleYellowSoulShooting(elapsed);
		}
	}

	private function handleYellowSoulShooting(elapsed:Float):Void
	{
		var shootJustPressed:Bool    = FlxG.keys.justPressed.ENTER  || FlxG.keys.justPressed.Z;
		var shootPressed:Bool        = FlxG.keys.pressed.ENTER      || FlxG.keys.pressed.Z;
		var shootJustReleased:Bool   = FlxG.keys.justReleased.ENTER || FlxG.keys.justReleased.Z;

		var gamepad = FlxG.gamepads.lastActive;
		if (gamepad != null)
		{
			if (gamepad.justPressed.A)   shootJustPressed  = true;
			if (gamepad.pressed.A)       shootPressed      = true;
			if (gamepad.justReleased.A)  shootJustReleased = true;
		}

		if (hudShootJustPressed)  shootJustPressed  = true;
		if (hudShootPressed)      shootPressed      = true;
		if (hudShootJustReleased) shootJustReleased = true;

		if (shootCooldown > 0)
		{
			shootCooldown -= elapsed;
		}

		if (shootJustPressed)
		{
			isCharging = true;
			chargeTimer = 0;
			isFullyCharged = false;
		}
		else if (isCharging && shootPressed)
		{
			chargeTimer += elapsed;
			updateChargeAnimation(elapsed);
		}
		else if (isCharging && (!shootPressed || shootJustReleased))
		{
			if (chargeTimer >= FULL_CHARGE_TIME || isFullyCharged)
			{
				fireBullet(true);
				FlxG.sound.play("assets/sounds/attacks/punch.wav", 0.85);
				triggerRecoil(true);
			}
			else
			{
				fireBullet(false);
				FlxG.sound.play("assets/sounds/click.ogg", 0.7);
				triggerRecoil(false);
			}
			resetChargingState();
		}
	}

	private function updateChargeAnimation(elapsed:Float):Void
	{
		var progress:Float = Math.min(1.0, chargeTimer / FULL_CHARGE_TIME);

		if (progress < 1.0)
		{
			scale.x = 1.0 + Math.sin(chargeTimer * 32.0) * 0.08;
			scale.y = 1.0 - Math.sin(chargeTimer * 32.0) * 0.08;

			var maxDist:Float = 26.0;
			var dist:Float = maxDist * Math.sin(progress * Math.PI);
			var rot:Float = progress * (Math.PI * 0.5);

			var soulCenterX:Float = x + (width * 0.5);
			var soulCenterY:Float = y + (height * 0.5);

			for (i in 0...4)
			{
				var ind = chargeIndicators[i];
				ind.visible = true;
				var baseAngle:Float = (i * (Math.PI * 0.5)) - (Math.PI * 0.5);
				var curAngle:Float = baseAngle + rot;

				ind.x = soulCenterX + (dist * Math.cos(curAngle)) - (ind.width * 0.5);
				ind.y = soulCenterY + (dist * Math.sin(curAngle)) - (ind.height * 0.5);
			}
		}
		else
		{
			for (ind in chargeIndicators)
			{
				ind.visible = false;
			}

			if (!isFullyCharged)
			{
				isFullyCharged = true;
				FlxG.sound.play("assets/sounds/attacks/power.wav", 0.7);

				if (Assets.exists("assets/costumes/soul/yellow-charged.png"))
				{
					loadGraphic("assets/costumes/soul/yellow-charged.png");
					updateHitbox();
					setSize(frameWidth * 0.75, frameHeight * 0.75);
					centerOffsets();
				}
				color = 0xFFFFFFFF;
			}
		}
	}

	private function resetChargingState():Void
	{
		isCharging = false;
		chargeTimer = 0;
		isFullyCharged = false;
		color = 0xFFFFFFFF;
		for (ind in chargeIndicators)
		{
			ind.visible = false;
		}
		var suffix = isInvulnerable ? "-hurt" : "";
		loadGraphic('assets/costumes/soul/${soulMode}${suffix}.png');
		updateHitbox();
		setSize(frameWidth * 0.75, frameHeight * 0.75);
		centerOffsets();
	}

	private function triggerRecoil(charged:Bool):Void
	{
		recoilOffset = charged ? -7.0 : -3.5;
		scale.set(charged ? 0.75 : 0.85, charged ? 1.25 : 1.15);
	}

	override public function draw():Void
	{
		if (isCharging && chargeTimer < FULL_CHARGE_TIME)
		{
			for (ind in chargeIndicators)
			{
				if (ind.visible)
				{
					ind.cameras = this.cameras;
					ind.draw();
				}
			}
		}

		var origX = x;
		x += recoilOffset;
		super.draw();
		x = origX;
	}

	private function fireBullet(charged:Bool):Void
	{
		if (onShoot != null)
		{
			var spawnX = x + width + 4;
			var spawnY = y + (height * 0.5) - (charged ? 18 : 12);
			onShoot(spawnX, spawnY, charged);
		}
	}

	private function handleMovement(elapsed:Float):Void
	{
		var moveX:Float = 0;
		var moveY:Float = 0;

		var left  = FlxG.keys.pressed.LEFT  || FlxG.keys.pressed.A;
		var right = FlxG.keys.pressed.RIGHT || FlxG.keys.pressed.D;
		var up    = FlxG.keys.pressed.UP    || FlxG.keys.pressed.W;
		var down  = FlxG.keys.pressed.DOWN  || FlxG.keys.pressed.S;

		var gamepad = FlxG.gamepads.lastActive;
		if (gamepad != null)
		{
			if (gamepad.pressed.DPAD_LEFT  || gamepad.analog.value.LEFT_STICK_X < -0.25) left  = true;
			if (gamepad.pressed.DPAD_RIGHT || gamepad.analog.value.LEFT_STICK_X >  0.25) right = true;
			if (gamepad.pressed.DPAD_UP    || gamepad.analog.value.LEFT_STICK_Y < -0.25) up    = true;
			if (gamepad.pressed.DPAD_DOWN  || gamepad.analog.value.LEFT_STICK_Y >  0.25) down  = true;
		}

		if (left)  moveX -= 1;
		if (right) moveX += 1;
		if (up)    moveY -= 1;
		if (down)  moveY += 1;

		if (moveX == 0 && moveY == 0 && (hudMoveX != 0 || hudMoveY != 0))
		{
			moveX = hudMoveX;
			moveY = hudMoveY;
		}

		if (moveX != 0 && moveY != 0)
		{
			var invSqrt2 = 0.70710678;
			moveX *= invSqrt2;
			moveY *= invSqrt2;
		}

		var speed = (FlxG.keys.pressed.SHIFT || FlxG.keys.pressed.X) ? FOCUS_SPEED : MOVE_SPEED;
		if (isCharging)
		{
			speed *= CHARGE_SLOWDOWN;
		}
		var stepX:Float = moveX * speed * elapsed;
		var stepY:Float = moveY * speed * elapsed;

		if (GameData.invertControls)
		{
			stepX = -stepX;
			stepY = -stepY;
		}

		x += stepX;
		y += stepY;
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