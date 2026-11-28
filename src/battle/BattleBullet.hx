package battle;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import openfl.utils.Assets;
import states.BattleState;
import utils.GameData;

class BattleBullet extends FlxSprite
{
	private static inline var SCRATCH_FPS:Float = 30.0;
	private static inline var DIAMOND_GRAPHIC:String = "assets/costumes/attacks/diamondVertical.png";
	private static inline var DIAMOND_HORIZ_GRAPHIC:String = "assets/costumes/attacks/diamondHorizontal.png";
	private static inline var SPADE_GRAPHIC:String = "assets/costumes/attacks/spade.png";
	private static inline var SCYTHE_GRAPHIC:String = "assets/costumes/attacks/scythe.png";
	private static inline var ACID_GRAPHIC:String = "assets/costumes/attacks/acid.png";
	private static inline var BOOT_GRAPHIC:String = "assets/costumes/attacks/boot.png";

	private var state:BattleState;
	private var attackType:String;
	private var manager:AttackManager;
	private var baseName:String;
	private var damageAmount:Float = 10;

	private var attackSpeed:Float = 0;
	private var localTime:Float = 0;
	private var baseScratchY:Float = 0;
	private var dirSign:Float = 1;

	private var startX:Float = 0;
	private var startY:Float = 0;
	private var targetX:Float = 0;
	private var targetY:Float = 0;
	private var progress:Float = 0;
	private var resolved:Bool = false;
	private var isSelectedGraphic:Bool = false;

	private var dirX:Float = 0;
	private var dirY:Float = 0;
	private var scytheSpeed:Float = 0;
	private var scytheRotSpeed:Float = 0;
	private var scytheDir:Int = 1;
	private var ringTimer:Float = 0;
	private var ringMoving:Bool = false;

	private var headPhase:String = "intro";
	private var headTimer:Float = 0;
	private var headStep:Int = 0;
	private var headBulletDir:Float = 0;
	private var miniHeadFrame:Int = 0;
	private var miniHeadAnimTimer:Float = 0;
	private var miniHeadFading:Bool = false;

	private var alphaTween:FlxTween;
	private var moveTween:FlxTween;
	private var scaleTween:FlxTween;

	public function new(state:BattleState, attackType:String, ?angleParam:Float = 0, ?manager:AttackManager = null)
	{
		super();
		this.state = state;
		this.attackType = attackType;
		this.manager = manager;

		switch (attackType)
		{
			case "diamond-vertical":
				initDiamondVertical();

			case "spades-horizontal//right1":
				initSpadeHorizontal(-340, 30, 340, false);
			case "spades-horizontal//right2":
				initSpadeHorizontal(-340, -90, 340, false);
			case "spades-horizontal//left1":
				initSpadeHorizontal(340, 90, -340, true);
			case "spades-horizontal//left2":
				initSpadeHorizontal(340, -30, -340, true);

			case "spades-wavy//right1":
				initSpadeWavy(-340, 30, 1, false);
			case "spades-wavy//right2":
				initSpadeWavy(-340, -90, 1, false);
			case "spades-wavy//left1":
				initSpadeWavy(340, 90, -1, true);
			case "spades-wavy//left2":
				initSpadeWavy(340, -30, -1, true);

			case "scythe":
				initScythe();

			case "diamond-target":
				initDiamondTarget(angleParam);

			case "chaos-ring":
				initChaosRing(angleParam);

			case "random-button":
				initRandomButton();

			case "queen-head":
				initQueenHead();

			case "mini-head":
				initMiniHead(angleParam);

			case "acid":
				initAcid();

			case "boot":
				initBoot();
		}
	}

	public function setSpawnPosition(flxX:Float, flxY:Float):Void
	{
		x = flxX;
		y = flxY;
	}

	private inline function toFlixelX(scratchX:Float):Float
	{
		return (FlxG.width * 0.5) + scratchX - (frameWidth * 0.5);
	}

	private inline function toFlixelY(scratchY:Float):Float
	{
		return (FlxG.height * 0.5) - scratchY - (frameHeight * 0.5);
	}

	private inline function toScratchX():Float
	{
		return (x - offset.x + (frameWidth * 0.5)) - (FlxG.width * 0.5);
	}

	private function loadGraphicSafe(primaryPath:String, ?fallbackPath:String):Void
	{
		if (Assets.exists(primaryPath))
		{
			loadGraphic(primaryPath);
		}
		else if (fallbackPath != null && Assets.exists(fallbackPath))
		{
			loadGraphic(fallbackPath);
		}
		else
		{
			makeGraphic(32, 32, FlxColor.MAGENTA);
		}
	}

	private function applyTightHitbox(scaleFactor:Float = 0.65):Void
	{
		updateHitbox();
		var newW = width * scaleFactor;
		var newH = height * scaleFactor;
		setSize(newW, newH);
		centerOffsets();
	}

	private function isOffScreen():Bool
	{
		return (x < -100 || x > FlxG.width + 100 || y < -100 || y > FlxG.height + 100);
	}

	private function initDiamondVertical():Void
	{
		loadGraphic(DIAMOND_GRAPHIC);
		applyTightHitbox(0.6);

		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 0;

		var scratchX = FlxG.random.int(-130, 130);
		var scratchY = -200;
		x = toFlixelX(scratchX) + offset.x;
		y = toFlixelY(scratchY) + offset.y;

		alphaTween = FlxTween.tween(this, {alpha: 1}, 1.0 / 3.0, {ease: FlxEase.linear});
	}

	private function initSpadeHorizontal(startScratchX:Float, scratchY:Float, endScratchX:Float, faceLeft:Bool):Void
	{
		loadGraphic(SPADE_GRAPHIC);
		applyTightHitbox(0.65);
		flipX = faceLeft;

		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 1;

		x = toFlixelX(startScratchX) + offset.x;
		y = toFlixelY(scratchY) + offset.y;

		var targetFlxX = toFlixelX(endScratchX) + offset.x;
		var duration:Float = GameData.attackNerfed ? 6.5 : 5.0;
		moveTween = FlxTween.tween(this, {x: targetFlxX}, duration, {
			ease: FlxEase.linear,
			onComplete: function(_)
			{
				kill();
			}
		});
	}

	private function initSpadeWavy(startScratchX:Float, scratchY:Float, dir:Float, faceLeft:Bool):Void
	{
		loadGraphic(SPADE_GRAPHIC);
		applyTightHitbox(0.65);
		flipX = faceLeft;

		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 1;

		baseScratchY = scratchY;
		dirSign = dir;
		localTime = 0;

		x = toFlixelX(startScratchX) + offset.x;
		y = toFlixelY(scratchY) + offset.y;
	}

	private function initRandomButton():Void
	{
		var options = ["act", "defend", "fight", "item", "magic", "spare"];
		baseName = FlxG.random.getObject(options);
		loadGraphic('assets/costumes/attacks/buttons/${baseName}.png');

		scale.set(2.5, 2.5);
		updateHitbox();

		var spawnSide = FlxG.random.int(1, 4);
		var sx:Float = 0;
		var sy:Float = 0;
		switch (spawnSide)
		{
			case 1:
				sx = FlxG.random.float(-360, 360);
				sy = 280;
			case 2:
				sx = FlxG.random.float(-360, 360);
				sy = -280;
			case 3:
				sx = -360;
				sy = FlxG.random.float(-280, 280);
			case 4:
				sx = 360;
				sy = FlxG.random.float(-280, 280);
		}

		startX = (FlxG.width * 0.5) + sx - (width * 0.5);
		startY = (FlxG.height * 0.5) - sy - (height * 0.5);
		targetX = (FlxG.width * 0.5) - sx - (width * 0.5);
		targetY = (FlxG.height * 0.5) + sy - (height * 0.5);

		x = startX;
		y = startY;
		progress = 0;
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!alive || !exists)
			return;

		switch (attackType)
		{
			case "diamond-vertical":
				updateDiamondVertical(elapsed);

			case "spades-horizontal//right1", "spades-horizontal//right2", "spades-horizontal//left1", "spades-horizontal//left2":
				checkSoulDamage();

			case "spades-wavy//right1", "spades-wavy//right2", "spades-wavy//left1", "spades-wavy//left2":
				updateSpadeWavy(elapsed);

			case "scythe":
				updateScythe(elapsed);

			case "diamond-target":
				updateDiamondTarget(elapsed);

			case "chaos-ring":
				updateChaosRing(elapsed);

			case "random-button":
				updateRandomButton(elapsed);

			case "queen-head":
				updateQueenHead(elapsed);

			case "mini-head":
				updateMiniHead(elapsed);

			case "acid":
				checkSoulDamage();

			case "boot":
				checkSoulDamage();
		}
	}

	private function updateDiamondVertical(elapsed:Float):Void
	{
		var accel:Float = GameData.attackNerfed ? 10.0 : 15.0;
		attackSpeed += accel * elapsed;

		y -= attackSpeed * SCRATCH_FPS * elapsed;

		if (alpha >= 0.35)
		{
			checkSoulDamage();
		}

		if (y + frameHeight < -20)
		{
			kill();
		}
	}

	private function updateSpadeWavy(elapsed:Float):Void
	{
		var speedScale:Float = GameData.attackNerfed ? 0.75 : 1.0;
		localTime += elapsed * speedScale;

		x += (136.0 * dirSign * speedScale) * elapsed;

		var rad = (localTime * 300.0) * (Math.PI / 180.0);
		var scratchY = baseScratchY + Math.sin(rad) * 30.0;
		y = toFlixelY(scratchY) + offset.y;

		checkSoulDamage();

		var sx = toScratchX();
		if ((dirSign > 0 && sx > 340) || (dirSign < 0 && sx < -340))
		{
			kill();
		}
	}

	private function updateRandomButton(elapsed:Float):Void
	{
		if (resolved)
			return;

		progress += elapsed / 3.0;
		var t = Math.min(progress, 1.0);
		var smoothFactor = t * t * (3 - 2 * t);

		x = startX + (targetX - startX) * smoothFactor;
		y = startY + (targetY - startY) * smoothFactor;

		var touchingSoul = (state.soul != null && state.soul.visible && overlaps(state.soul));

		if (touchingSoul)
		{
			if (!isSelectedGraphic)
			{
				isSelectedGraphic = true;
				loadGraphic('assets/costumes/attacks/buttons/${baseName}-selected.png');
				scale.set(2.5, 2.5);
				updateHitbox();
			}

			var pointerHeld:Bool = false;
			#if FLX_TOUCH
			for (touch in FlxG.touches.list)
			{
				if (touch.pressed)
				{
					pointerHeld = true;
					break;
				}
			}
			#end

			#if (mobile || android || ios)
			if (FlxG.mouse.pressed)
			{
				pointerHeld = true;
			}
			#end

			var confirmPressed = FlxG.keys.justPressed.ENTER
				|| FlxG.keys.justPressed.Z
				|| (FlxG.mouse.overlaps(this) && (FlxG.mouse.justPressed || FlxG.mouse.pressed))
				|| (FlxG.gamepads.lastActive != null && FlxG.gamepads.lastActive.justPressed.A)
				|| pointerHeld;

			if (confirmPressed)
			{
				triggerButtonEffect();
				return;
			}
		}
		else if (isSelectedGraphic)
		{
			isSelectedGraphic = false;
			loadGraphic('assets/costumes/attacks/buttons/${baseName}.png');
			scale.set(2.5, 2.5);
			updateHitbox();
		}

		if (progress >= 1.0)
		{
			kill();
		}
	}

	private function checkSoulDamage():Void
	{
		if (state.soul == null || !state.soul.visible || state.soul.isInvulnerable)
			return;

		if (overlaps(state.soul) && FlxG.pixelPerfectOverlap(this, state.soul))
		{
			state.damagePlayer(damageAmount);
			FlxG.sound.play("assets/sounds/hurt.ogg");
			kill();
		}
	}

	private function triggerButtonEffect():Void
	{
		resolved = true;
		visible = false;

		switch (baseName)
		{
			case "act":
				state.damageBoss(50);
				state.healPlayer(10);
				FlxG.sound.play("assets/sounds/attacks/power.ogg");
			case "defend":
				state.healPlayer(20);
				FlxG.sound.play("assets/sounds/attacks/power.ogg");
			case "fight":
				state.damageBoss(100);
				FlxG.sound.play("assets/sounds/attacks/power.ogg");
			case "item":
				state.healPlayer(10);
				FlxG.sound.play("assets/sounds/attacks/power.ogg");
			case "magic":
				state.healPlayer(90);
				FlxG.sound.play("assets/sounds/attacks/power.ogg");
			case "spare":
				FlxG.sound.play("assets/sounds/fail.ogg");
		}

		kill();
	}

	private function initScythe():Void
	{
		loadGraphic(SCYTHE_GRAPHIC);
		applyTightHitbox(0.7);

		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 1;

		var baseSpeed:Float = GameData.attackNerfed ? 300.0 : 400.0;
		var randScratchY:Float = FlxG.random.float(-132, 132);

		scytheDir = FlxG.random.int(1, 2);
		if (scytheDir == 1)
		{
			scytheSpeed = -baseSpeed;
			scytheRotSpeed = 15.0 * SCRATCH_FPS;
			x = toFlixelX(340) + offset.x;
			y = toFlixelY(randScratchY) + offset.y;
		}
		else
		{
			scytheSpeed = baseSpeed;
			scytheRotSpeed = -15.0 * SCRATCH_FPS;
			x = toFlixelX(-340) + offset.x;
			y = toFlixelY(randScratchY) + offset.y;
		}
	}

	private function updateScythe(elapsed:Float):Void
	{
		x += scytheSpeed * elapsed;
		angle += scytheRotSpeed * elapsed;

		checkSoulDamage();

		var sx = toScratchX();
		if (scytheDir == 1 && sx < -340)
		{
			kill();
		}
		else if (scytheDir == 2 && sx > 340)
		{
			kill();
		}
	}

	private function initDiamondTarget(localAngle:Float):Void
	{
		loadGraphic(DIAMOND_HORIZ_GRAPHIC);
		damageAmount = GameData.attackNerfed ? 6 : 10;

		scale.set(1.5, 1.5);
		applyTightHitbox(0.65);
		scale.set(0, 0);
		alpha = 0;

		var angleRad:Float = localAngle * (Math.PI / 180.0);
		var scratchX:Float = 220.0 * Math.cos(angleRad);
		var scratchY:Float = 220.0 * Math.sin(angleRad);

		x = toFlixelX(scratchX) + offset.x;
		y = toFlixelY(scratchY) + offset.y;

		var bulletCenterX:Float = (FlxG.width * 0.5) + scratchX;
		var bulletCenterY:Float = (FlxG.height * 0.5) - scratchY;

		var soulCenterX:Float = (state.soul != null) ? (state.soul.x + (state.soul.width * 0.5)) : (FlxG.width * 0.5);
		var soulCenterY:Float = (state.soul != null) ? (state.soul.y + (state.soul.height * 0.5)) : (FlxG.height * 0.5);

		var dx:Float = soulCenterX - bulletCenterX;
		var dy:Float = soulCenterY - bulletCenterY;
		var dist:Float = Math.sqrt(dx * dx + dy * dy);
		if (dist <= 0) dist = 1.0;

		dirX = dx / dist;
		dirY = dy / dist;
		angle = Math.atan2(dy, dx) * (180.0 / Math.PI);

		attackSpeed = 0;
		scaleTween = FlxTween.tween(scale, {x: 1.5, y: 1.5}, 0.1, {ease: FlxEase.linear});
		alphaTween = FlxTween.tween(this, {alpha: 1.0}, 0.1, {ease: FlxEase.linear});
	}

	private function updateDiamondTarget(elapsed:Float):Void
	{
		var accel:Float = GameData.attackNerfed ? 15.0 : 20.0;
		attackSpeed += accel * elapsed;

		var step:Float = attackSpeed * SCRATCH_FPS * elapsed;
		x += dirX * step;
		y += dirY * step;

		if (alpha >= 0.35)
		{
			checkSoulDamage();
		}

		if (isOffScreen())
		{
			kill();
		}
	}

	private function initChaosRing(localAngle:Float):Void
	{
		loadGraphic(SPADE_GRAPHIC);
		damageAmount = GameData.attackNerfed ? 6 : 10;

		scale.set(1.5, 1.5);
		applyTightHitbox(0.65);
		scale.set(0, 0);
		alpha = 0;
		color = 0xFFCCCCCC;

		var angleRad:Float = localAngle * (Math.PI / 180.0);
		var scratchX:Float = 220.0 * Math.cos(angleRad);
		var scratchY:Float = 220.0 * Math.sin(angleRad);

		x = toFlixelX(scratchX) + offset.x;
		y = toFlixelY(scratchY) + offset.y;

		var bulletCenterX:Float = (FlxG.width * 0.5) + scratchX;
		var bulletCenterY:Float = (FlxG.height * 0.5) - scratchY;

		var soulCenterX:Float = (state.soul != null) ? (state.soul.x + (state.soul.width * 0.5)) : (FlxG.width * 0.5);
		var soulCenterY:Float = (state.soul != null) ? (state.soul.y + (state.soul.height * 0.5)) : (FlxG.height * 0.5);

		var dx:Float = soulCenterX - bulletCenterX;
		var dy:Float = soulCenterY - bulletCenterY;
		var dist:Float = Math.sqrt(dx * dx + dy * dy);
		if (dist <= 0) dist = 1.0;

		dirX = dx / dist;
		dirY = dy / dist;
		angle = Math.atan2(dy, dx) * (180.0 / Math.PI);

		ringTimer = 0;
		ringMoving = false;
		attackSpeed = 0;

		scaleTween = FlxTween.tween(scale, {x: 1.5, y: 1.5}, 0.2, {ease: FlxEase.linear});
		alphaTween = FlxTween.tween(this, {alpha: 1.0}, 0.2, {ease: FlxEase.linear});
	}

	private function updateChaosRing(elapsed:Float):Void
	{
		ringTimer += elapsed;

		if (!ringMoving)
		{
			if (ringTimer >= 1.7 && ringTimer < 2.2)
			{
				var t:Float = (ringTimer - 1.7) / 0.5;
				var val:Int = Std.int(0xCC + (0xFF - 0xCC) * t);
				color = FlxColor.fromRGB(val, val, val);
			}
			else if (ringTimer >= 2.2)
			{
				color = FlxColor.WHITE;
				ringMoving = true;
			}
			return;
		}

		var accel:Float = GameData.attackNerfed ? 10.0 : 15.0;
		attackSpeed += accel * elapsed;

		var step:Float = attackSpeed * SCRATCH_FPS * elapsed;
		x += dirX * step;
		y += dirY * step;

		checkSoulDamage();

		if (isOffScreen())
		{
			kill();
		}
	}

	private function initQueenHead():Void
	{
		loadGraphicSafe("assets/costumes/attacks/queenHeads/start0.png", SPADE_GRAPHIC);
		scale.set(1.75, 1.75);
		applyTightHitbox(0.65);

		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 0;
		angle = 0;

		var spawnSide:Int = FlxG.random.int(1, 4);
		var sx:Float = 0;
		var sy:Float = 0;

		switch (spawnSide)
		{
			case 1:
				sx = FlxG.random.float(-260, 260);
				sy = 200;
			case 2:
				sx = FlxG.random.float(-260, 260);
				sy = -200;
			case 3:
				sx = -260;
				sy = FlxG.random.float(-140, 140);
			case 4:
				sx = 260;
				sy = FlxG.random.float(-140, 140);
		}

		x = toFlixelX(sx) + offset.x;
		y = toFlixelY(sy) + offset.y;

		headPhase = "fade_in";
		headTimer = 0;
		headStep = 0;
		alphaTween = FlxTween.tween(this, {alpha: 1.0}, 1.0, {
			ease: FlxEase.quadOut,
			onComplete: function(_)
			{
				if (!alive || !exists) return;
				headPhase = "laugh";
				headTimer = 0;
				headStep = 0;
				loadGraphicSafe("assets/costumes/attacks/queenHeads/start1.png", SPADE_GRAPHIC);
				scale.set(1.75, 1.75);
				if (Assets.exists("assets/sounds/attacks/queenLaugh.ogg"))
				{
					FlxG.sound.play("assets/sounds/attacks/queenLaugh.ogg", 0.75);
				}
			}
		});
	}

	private function updateQueenHead(elapsed:Float):Void
	{
		checkSoulDamage();

		if (headPhase == "laugh")
		{
			headTimer += elapsed;
			if (headStep < 8)
			{
				var isStart2:Bool = (headStep % 2 == 1);
				var targetDur:Float = isStart2 ? 0.15 : 0.1;
				if (headTimer >= targetDur)
				{
					headTimer -= targetDur;
					headStep++;
					if (headStep < 8)
					{
						var nextSprite:String = (headStep % 2 == 1)
							? "assets/costumes/attacks/queenHeads/start2.png"
							: "assets/costumes/attacks/queenHeads/start1.png";
						loadGraphicSafe(nextSprite, SPADE_GRAPHIC);
						scale.set(1.75, 1.75);
					}
				}
			}
			else
			{
				headPhase = "burst";
				headTimer = 0;
				headStep = 0;
				headBulletDir = FlxG.random.float(0, 36);
			}
		}
		else if (headPhase == "burst")
		{
			var centerX:Float = x - offset.x + (frameWidth * 0.5);
			var centerY:Float = y - offset.y + (frameHeight * 0.5);

			for (i in 0...10)
			{
				if (manager != null)
				{
					manager.spawnBullet("mini-head", headBulletDir, centerX, centerY);
				}
				headBulletDir += 36.0;
			}

			headPhase = "explode";
			headTimer = 0;
			headStep = 0;
			loadGraphicSafe("assets/costumes/attacks/queenHeads/explode0.png", SPADE_GRAPHIC);
			scale.set(1.75, 1.75);
			if (Assets.exists("assets/sounds/attacks/queenHeadExplosion.ogg"))
			{
				FlxG.sound.play("assets/sounds/attacks/queenHeadExplosion.ogg", 0.75);
			}
		}
		else if (headPhase == "explode")
		{
			headTimer += elapsed;
			if (headStep < 4)
			{
				if (headTimer >= 0.2)
				{
					headTimer -= 0.2;
					headStep++;
					if (headStep < 4)
					{
						var nextExplode:String = (headStep % 2 == 1)
							? "assets/costumes/attacks/queenHeads/explode1.png"
							: "assets/costumes/attacks/queenHeads/explode0.png";
						loadGraphicSafe(nextExplode, SPADE_GRAPHIC);
						scale.set(1.75, 1.75);
					}
				}
			}
			else
			{
				headPhase = "fade_out";
				alphaTween = FlxTween.tween(this, {alpha: 0.0}, 0.5, {
					ease: FlxEase.linear,
					onComplete: function(_)
					{
						kill();
					}
				});
			}
		}
	}

	private function initMiniHead(bulletDir:Float):Void
	{
		loadMiniHeadFrame(1);
		scale.set(1.25, 1.25);
		applyTightHitbox(0.65);

		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 1.0;
		attackSpeed = 6.0;
		miniHeadFrame = 0;
		miniHeadAnimTimer = 0;
		miniHeadFading = false;

		angle = 0;
		var rad:Float = (bulletDir - 90.0) * (Math.PI / 180.0);
		dirX = Math.cos(rad);
		dirY = Math.sin(rad);

		x = (FlxG.width * 0.5) - (frameWidth * 0.5) + offset.x;
		y = (FlxG.height * 0.5) - (frameHeight * 0.5) + offset.y;
	}

	private function loadMiniHeadFrame(frameNum:Int):Void
	{
		loadGraphicSafe('assets/costumes/attacks/queenMiniHeads/${frameNum}.png', SPADE_GRAPHIC);
	}

	private function updateMiniHead(elapsed:Float):Void
	{
		if (miniHeadFading)
			return;

		if (attackSpeed > 0)
		{
			miniHeadAnimTimer += elapsed;
			if (miniHeadAnimTimer >= (1.0 / 15.0))
			{
				miniHeadAnimTimer = 0;
				miniHeadFrame++;
				var costumeNum:Int = 1 + (miniHeadFrame % 8);
				loadMiniHeadFrame(costumeNum);
			}

			var step:Float = attackSpeed * SCRATCH_FPS * elapsed;
			x += dirX * step;
			y += dirY * step;

			var decel:Float = FlxG.random.float(0.01, 0.05) * SCRATCH_FPS * elapsed;
			attackSpeed = Math.max(0, attackSpeed - decel);

			checkSoulDamage();

			if (isOffScreen())
			{
				kill();
			}
		}
		else
		{
			miniHeadFading = true;
			alphaTween = FlxTween.tween(this, {alpha: 0.0}, 1.0, {
				ease: FlxEase.quadIn,
				onComplete: function(_)
				{
					kill();
				}
			});
		}
	}

	private function initAcid():Void
	{
		loadGraphicSafe(ACID_GRAPHIC, DIAMOND_GRAPHIC);
		scale.set(1.5, 1.5);
		applyTightHitbox(0.65);

		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 1.0;

		var scratchX:Float = FlxG.random.float(-132, 132);
		var startScratchY:Float = 320;
		var endScratchY:Float = -340;

		x = toFlixelX(scratchX) + offset.x;
		y = toFlixelY(startScratchY) + offset.y;

		var targetFlxY:Float = toFlixelY(endScratchY) + offset.y;
		var duration:Float = GameData.attackNerfed ? 3.8 : 3.0;

		moveTween = FlxTween.tween(this, {y: targetFlxY}, duration, {
			ease: FlxEase.quadIn,
			onComplete: function(_)
			{
				kill();
			}
		});
	}

	private function initBoot():Void
	{
		loadGraphicSafe(BOOT_GRAPHIC, SPADE_GRAPHIC);
		scale.set(3.0, 3.0);
		updateHitbox();

		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 1.0;

		var bootXOptions:Array<Float> = [-80, 0, 80];
		var scratchX:Float = FlxG.random.getObject(bootXOptions);

		var baseFlxX:Float = toFlixelX(scratchX) + offset.x;
		x = baseFlxX;
		y = toFlixelY(370) + offset.y;

		var yStep1:Float = toFlixelY(280) + offset.y;
		var yWindup:Float = toFlixelY(292) + offset.y;
		var yStep2:Float = toFlixelY(-13) + offset.y;

		var telegraphHold:Float = GameData.attackNerfed ? 0.65 : 0.55;
		var dropDuration:Float = GameData.attackNerfed ? 0.22 : 0.18;

		moveTween = FlxTween.tween(this, {y: yStep1}, 0.15, {
			ease: FlxEase.quadOut,
			onComplete: function(_)
			{
				if (!alive || !exists) return;
				if (Assets.exists("assets/sounds/attacks/punch.ogg"))
				{
					FlxG.sound.play("assets/sounds/attacks/punch.ogg", 0.75);
				}

				moveTween = FlxTween.tween(this, {y: yWindup}, telegraphHold, {
					ease: FlxEase.sineInOut,
					onComplete: function(_)
					{
						if (!alive || !exists) return;

						moveTween = FlxTween.tween(this, {y: yStep2}, dropDuration, {
							ease: FlxEase.quadIn,
							onComplete: function(_)
							{
								if (!alive || !exists) return;
								if (Assets.exists("assets/sounds/attacks/impact.ogg"))
								{
									FlxG.sound.play("assets/sounds/attacks/impact.ogg", 1.0);
								}

								new FlxTimer().start(0.12, function(_)
								{
									if (!alive || !exists) return;
									alphaTween = FlxTween.tween(this, {alpha: 0.0}, 0.15, {
										ease: FlxEase.quadIn,
										onComplete: function(_)
										{
											kill();
										}
									});
								});
							}
						});
					}
				});
			}
		});
	}

	override public function kill():Void
	{
		if (alphaTween != null)
		{
			alphaTween.cancel();
			alphaTween = null;
		}
		if (moveTween != null)
		{
			moveTween.cancel();
			moveTween = null;
		}
		if (scaleTween != null)
		{
			scaleTween.cancel();
			scaleTween = null;
		}
		super.kill();
	}
}