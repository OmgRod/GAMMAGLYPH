package battle;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.math.FlxRect;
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
	private static inline var DIAMOND_GRAPHIC:String       = "assets/costumes/attacks/diamondVertical.png";
	private static inline var DIAMOND_HORIZ_GRAPHIC:String = "assets/costumes/attacks/diamondHorizontal.png";
	private static inline var SPADE_GRAPHIC:String         = "assets/costumes/attacks/spade.png";
	private static inline var SCYTHE_GRAPHIC:String        = "assets/costumes/attacks/scythe.png";
	private static inline var ACID_GRAPHIC:String          = "assets/costumes/attacks/acid.png";
	private static inline var BOOT_GRAPHIC:String          = "assets/costumes/attacks/boot.png";

	private static inline var SPAMTON_IDLE:String = "assets/costumes/enemies/battle/spamton/idle1.png";

	private var state:BattleState;
	private var attackType:String;
	private var manager:AttackManager;
	private var baseName:String;
	private var damageAmount:Float = 10;

	public var isDestructible:Bool = false;
	public var isPowerful:Bool = false;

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

	private var headDir:String = "right";
	private var headFired:Bool = false;
	private var headBurstTimer:Float = 0;
	private var headBurstInterval:Float = 0.75;
	private var headBurstCount:Int = 0;
	private var headBurstMax:Int = 3;

	private var truckCargo:String = "mail";

	private var heartPhase:String = "bounce";
	private var heartBounceTimer:Float = 0;
	private var heartBounceDir:Int = 1;
	private var heartFireTimer:Float = 0;
	private var heartFireInterval:Float = 1.3;
	private var heartIsHard:Bool = false;
	private var heartHP:Int = 20;

	private var pipiVX:Float = 0;
	private var pipiVY:Float = 0;
	private var pipiHasFired:Bool = false;
	private var pipiBounceCooldown:Float = 0;
	private var pipiTimeLived:Float = 0;

	private var facePartKind:String = "eyes";
	private var facePartIndex:Int = 0;
	private var facePartHP:Int = 16;
	private var faceShootTimer:Float = 0;
	private var faceShootInterval:Float = 1.65;
	private var facePartAlive:Bool = true;
	private var faceSolo:Bool = false;

	private var inhaleTimer:Float = 0;

	private var localTimers:Array<FlxTimer> = [];

	private var starPivotX:Float = 0;
	private var starPivotY:Float = 0;
	private var starDir:Float = -90;
	private var starFrame:Float = 0;
	private var starRadius:Float = 100;
	private var starLastCostume:Int = 1;
	private var starHasEnteredScreen:Bool = false;

	private function initStar():Void
	{
		starPivotX = FlxG.width * 0.5;
		starPivotY = 0;
		starDir = 90;
		starFrame = 0;
		starRadius = FlxG.random.float(50, 450);
		starLastCostume = 1;
		starHasEnteredScreen = false;

		var starScale:Float = FlxG.random.float(0.45, 1.0);
		if (openfl.utils.Assets.exists("assets/costumes/attacks/star1.png"))
		{
			loadGraphic("assets/costumes/attacks/star1.png");
		}
		else
		{
			makeGraphic(16, 16, flixel.util.FlxColor.YELLOW);
		}
		scale.set(starScale, starScale);
		updateHitbox();

		var rad:Float = starDir * Math.PI / 180;
		x = starPivotX + starRadius * Math.sin(rad) - width * 0.5;
		y = starPivotY + starRadius * Math.cos(rad) - height * 0.5;
	}

	private function updateStar(elapsed:Float):Void
	{
		starDir -= 90 * elapsed;
		starFrame += 30 * elapsed;

		var costumeIdx:Int = 1 + (Std.int(starFrame / 5) % 2);
		if (costumeIdx != starLastCostume)
		{
			starLastCostume = costumeIdx;
			var path:String = 'assets/costumes/attacks/star${costumeIdx}.png';
			if (openfl.utils.Assets.exists(path))
			{
				loadGraphic(path);
				updateHitbox();
			}
		}

		var rad:Float = starDir * Math.PI / 180;
		x = starPivotX + starRadius * Math.sin(rad) - width * 0.5;
		y = starPivotY + starRadius * Math.cos(rad) - height * 0.5;

		var onScreen:Bool = (x + width > 0 && x < FlxG.width && y + height > 0 && y < FlxG.height);
		if (onScreen)
		{
			starHasEnteredScreen = true;
		}
		else if (starHasEnteredScreen)
		{
			kill();
			return;
		}

		checkSoulDamage();
	}

	private var lightningSpeed:Float = 0;

	private function initLightning(scratchX:Float):Void
	{
		lightningSpeed = 0;
		if (openfl.utils.Assets.exists("assets/costumes/attacks/lightning.png"))
		{
			loadGraphic("assets/costumes/attacks/lightning.png");
		}
		else
		{
			makeGraphic(12, 32, flixel.util.FlxColor.CYAN);
		}
		scale.set(2.0, 2.0);
		updateHitbox();
		alpha = 0.0;

		x = (FlxG.width * 0.5) + scratchX - (width * 0.5);
		y = 20;
	}

	private function updateLightning(elapsed:Float):Void
	{
		if (alpha < 1.0)
		{
			alpha = Math.min(1.0, alpha + 1.5 * elapsed);
		}

		if (lightningSpeed < 7.5)
		{
			lightningSpeed = Math.min(7.5, lightningSpeed + 6.0 * elapsed);
		}

		y += lightningSpeed * 30.0 * elapsed;

		if (y > FlxG.height)
		{
			kill();
			return;
		}

		checkSoulDamage();
	}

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

			case "star":
				initStar();

			case "lightning":
				initLightning(angleParam);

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

			case "flying-head//right":
				initFlyingHead("right");
			case "flying-head//left":
				initFlyingHead("left");
			case "flying-head//up":
				initFlyingHead("up");
			case "flying-head//down":
				initFlyingHead("down");

			case "arm-cannon-bullet":
				initArmCannonBullet();

			case "mail-truck//mail":
				initMailTruck("mail");
			case "mail-truck//head":
				initMailTruck("head");
			case "mail-truck//bomb":
				initMailTruck("bomb");

			case "chained-heart//easy":
				initChainedHeart(false);
			case "chained-heart//hard":
				initChainedHeart(true);
			case "chained-heart-mini":
				initChainedHeartMini();

			case "pipi":
				initPipi();

			case "pipi-mini-head":
				initPipiMiniHead(angleParam);

			case "face-part//eyes":
				initFacePart("eyes", (angleParam != null && angleParam >= 1));
			case "face-part//nose":
				initFacePart("nose", (angleParam != null && angleParam >= 1));
			case "face-part//mouth":
				initFacePart("mouth", (angleParam != null && angleParam >= 1));
			case "face-diamond":
				initFaceDiamond(angleParam);

			case "neo-inhale":
				initNeoInhale();
			case "neo-face-bullet":
				initNeoFaceBullet();

			case "heart-fan":
				initHeartFan(angleParam);

			case "spamton-bullet":
				initSpamtonBullet(angleParam);
		}
	}

	public function setSpawnPosition(flxX:Float, flxY:Float):Void
	{
		x = flxX - (width * 0.5);
		y = flxY - (height * 0.5);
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

	private function getPlayBounds():FlxRect
	{
		if (state != null && state.boxBounds != null && state.boxBounds.width > 0 && state.boxBounds.height > 0)
		{
			return state.boxBounds;
		}
		return FlxRect.get(FlxG.width * 0.25, FlxG.height * 0.2, FlxG.width * 0.5, FlxG.height * 0.6);
	}

	private function isOutsidePlayBounds(margin:Float = 24):Bool
	{
		var b = getPlayBounds();
		return (x + width < b.x - margin
			|| x > b.right + margin
			|| y + height < b.y - margin
			|| y > b.bottom + margin);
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
			makeGraphic(20, 20, FlxColor.MAGENTA);
		}
	}

	private function applyTightHitbox(scaleFactor:Float = 0.65):Void
	{
		updateHitbox();
		var newW = Math.max(4, width * scaleFactor);
		var newH = Math.max(4, height * scaleFactor);
		setSize(newW, newH);
		centerOffsets();
	}

	private function isOffScreen():Bool
	{
		return (x < -200 || x > FlxG.width + 200 || y < -200 || y > FlxG.height + 200);
	}

	private function localTimer(delay:Float, cb:FlxTimer->Void):FlxTimer
	{
		var t = new FlxTimer().start(delay, cb);
		localTimers.push(t);
		return t;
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

			case "star":
				updateStar(elapsed);

			case "lightning":
				updateLightning(elapsed);

			case "spades-horizontal//right1", "spades-horizontal//right2",
			     "spades-horizontal//left1",  "spades-horizontal//left2":
				checkSoulDamage();

			case "spades-wavy//right1", "spades-wavy//right2",
			     "spades-wavy//left1",  "spades-wavy//left2":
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

			case "acid", "boot":
				checkSoulDamage();

			case "flying-head//right", "flying-head//left",
			     "flying-head//up",    "flying-head//down":
				updateFlyingHead(elapsed);

			case "arm-cannon-bullet":
				updateDirectional(elapsed);
				checkSoulDamage();
				if (isOutsidePlayBounds(16)) kill();

			case "mail-truck//mail", "mail-truck//head", "mail-truck//bomb":
				updateMailTruck(elapsed);

			case "chained-heart//easy", "chained-heart//hard":
				updateChainedHeart(elapsed);

			case "chained-heart-mini":
				updateDirectional(elapsed);
				checkSoulDamage();
				if (isOutsidePlayBounds(12)) kill();

			case "pipi":
				updatePipi(elapsed);

			case "pipi-mini-head":
				updateDirectional(elapsed);
				checkSoulDamage();
				if (isOutsidePlayBounds(12)) kill();

			case "face-part//eyes", "face-part//nose", "face-part//mouth":
				updateFacePart(elapsed);

			case "face-diamond":
				updateDirectional(elapsed);
				checkSoulDamage();
				if (isOutsidePlayBounds(12)) kill();

			case "neo-inhale":
				updateNeoInhale(elapsed);

			case "neo-face-bullet":
				updateDirectional(elapsed);
				checkSoulDamage();
				if (isOutsidePlayBounds(20)) kill();

			case "heart-fan", "spamton-bullet":
				updateDirectional(elapsed);
				checkSoulDamage();
				if (isOutsidePlayBounds(12)) kill();
		}
	}

	private function initDiamondVertical():Void
	{
		loadGraphic(DIAMOND_GRAPHIC);
		applyTightHitbox(0.6);
		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 0;
		var scratchX = FlxG.random.int(-130, 130);
		x = toFlixelX(scratchX) + offset.x;
		y = toFlixelY(-200) + offset.y;
		alphaTween = FlxTween.tween(this, {alpha: 1}, 1.0 / 3.0, {ease: FlxEase.linear});
	}

	private function updateDiamondVertical(elapsed:Float):Void
	{
		var accel:Float = GameData.attackNerfed ? 10.0 : 15.0;
		attackSpeed += accel * elapsed;
		y -= attackSpeed * SCRATCH_FPS * elapsed;
		if (alpha >= 0.35) checkSoulDamage();
		if (y + frameHeight < -20) kill();
	}

	private function initSpadeHorizontal(startScratchX:Float, scratchY:Float, endScratchX:Float, faceLeft:Bool):Void
	{
		loadGraphic(SPADE_GRAPHIC);
		applyTightHitbox(0.65);
		flipX = faceLeft;
		damageAmount = GameData.attackNerfed ? 6 : 10;
		x = toFlixelX(startScratchX) + offset.x;
		y = toFlixelY(scratchY) + offset.y;
		var targetFlxX = toFlixelX(endScratchX) + offset.x;
		var dur:Float = GameData.attackNerfed ? 6.5 : 5.0;
		moveTween = FlxTween.tween(this, {x: targetFlxX}, dur, {ease: FlxEase.linear, onComplete: function(_) { kill(); }});
	}

	private function initSpadeWavy(startScratchX:Float, scratchY:Float, dir:Float, faceLeft:Bool):Void
	{
		loadGraphic(SPADE_GRAPHIC);
		applyTightHitbox(0.65);
		flipX = faceLeft;
		damageAmount = GameData.attackNerfed ? 6 : 10;
		baseScratchY = scratchY;
		dirSign = dir;
		localTime = 0;
		x = toFlixelX(startScratchX) + offset.x;
		y = toFlixelY(scratchY) + offset.y;
	}

	private function updateSpadeWavy(elapsed:Float):Void
	{
		var speedScale:Float = GameData.attackNerfed ? 0.75 : 1.0;
		localTime += elapsed * speedScale;
		x += (136.0 * dirSign * speedScale) * elapsed;
		var rad = (localTime * 300.0) * (Math.PI / 180.0);
		y = toFlixelY(baseScratchY + Math.sin(rad) * 30.0) + offset.y;
		checkSoulDamage();
		var sx = toScratchX();
		if ((dirSign > 0 && sx > 340) || (dirSign < 0 && sx < -340)) kill();
	}

	private function initRandomButton():Void
	{
		var options = ["act", "defend", "fight", "item", "magic", "spare"];
		baseName = FlxG.random.getObject(options);
		loadGraphic('assets/costumes/attacks/buttons/${baseName}.png');
		scale.set(2.5, 2.5);
		updateHitbox();
		var spawnSide = FlxG.random.int(1, 4);
		var sx:Float = 0; var sy:Float = 0;
		switch (spawnSide)
		{
			case 1: sx = FlxG.random.float(-360, 360); sy = 280;
			case 2: sx = FlxG.random.float(-360, 360); sy = -280;
			case 3: sx = -360; sy = FlxG.random.float(-280, 280);
			case 4: sx = 360;  sy = FlxG.random.float(-280, 280);
		}
		startX  = (FlxG.width * 0.5) + sx - (width * 0.5);
		startY  = (FlxG.height * 0.5) - sy - (height * 0.5);
		targetX = (FlxG.width * 0.5) - sx - (width * 0.5);
		targetY = (FlxG.height * 0.5) + sy - (height * 0.5);
		x = startX; y = startY; progress = 0;
	}

	private function updateRandomButton(elapsed:Float):Void
	{
		if (resolved) return;

		progress += elapsed / 3.0;
		var t = Math.min(progress, 1.0);
		var sf = t * t * (3 - 2 * t);
		x = startX + (targetX - startX) * sf;
		y = startY + (targetY - startY) * sf;

		var touchingSoul = (state.soul != null && state.soul.visible && overlaps(state.soul));

		if (touchingSoul)
		{
			if (!isSelectedGraphic)
			{
				isSelectedGraphic = true;
				loadGraphic('assets/costumes/attacks/buttons/${baseName}-selected.png');
				scale.set(2.5, 2.5); updateHitbox();
			}
			var pointerHeld:Bool = false;
			#if FLX_TOUCH
			for (touch in FlxG.touches.list) if (touch.pressed) { pointerHeld = true; break; }
			#end
			#if (mobile || android || ios)
			if (FlxG.mouse.pressed) pointerHeld = true;
			#end
			var confirmPressed = FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.Z
				|| (FlxG.mouse.overlaps(this) && (FlxG.mouse.justPressed || FlxG.mouse.pressed))
				|| (FlxG.gamepads.lastActive != null && FlxG.gamepads.lastActive.justPressed.A)
				|| pointerHeld;
			if (confirmPressed) { triggerButtonEffect(); return; }
		}
		else if (isSelectedGraphic)
		{
			isSelectedGraphic = false;
			loadGraphic('assets/costumes/attacks/buttons/${baseName}.png');
			scale.set(2.5, 2.5); updateHitbox();
		}

		if (progress >= 1.0) kill();
	}

	private function triggerButtonEffect():Void
	{
		resolved = true; visible = false;
		switch (baseName)
		{
			case "act":    state.damageBoss(50); state.healPlayer(10);  FlxG.sound.play("assets/sounds/attacks/power.wav");
			case "defend":                        state.healPlayer(20);  FlxG.sound.play("assets/sounds/attacks/power.wav");
			case "fight":  state.damageBoss(100);                       FlxG.sound.play("assets/sounds/attacks/power.wav");
			case "item":                          state.healPlayer(10);  FlxG.sound.play("assets/sounds/attacks/power.wav");
			case "magic":                         state.healPlayer(90);  FlxG.sound.play("assets/sounds/attacks/power.wav");
			case "spare":                                                FlxG.sound.play("assets/sounds/fail.wav");
		}
		kill();
	}

	private function initScythe():Void
	{
		loadGraphic(SCYTHE_GRAPHIC);
		applyTightHitbox(0.7);
		damageAmount = GameData.attackNerfed ? 6 : 10;
		var baseSpeed:Float = GameData.attackNerfed ? 300.0 : 400.0;
		var randScratchY:Float = FlxG.random.float(-132, 132);
		scytheDir = FlxG.random.int(1, 2);
		if (scytheDir == 1)
		{
			scytheSpeed = -baseSpeed; scytheRotSpeed = 15.0 * SCRATCH_FPS;
			x = toFlixelX(340) + offset.x; y = toFlixelY(randScratchY) + offset.y;
		}
		else
		{
			scytheSpeed = baseSpeed; scytheRotSpeed = -15.0 * SCRATCH_FPS;
			x = toFlixelX(-340) + offset.x; y = toFlixelY(randScratchY) + offset.y;
		}
	}

	private function updateScythe(elapsed:Float):Void
	{
		x += scytheSpeed * elapsed;
		angle += scytheRotSpeed * elapsed;
		checkSoulDamage();
		var sx = toScratchX();
		if ((scytheDir == 1 && sx < -340) || (scytheDir == 2 && sx > 340)) kill();
	}

	private function initDiamondTarget(localAngle:Float):Void
	{
		loadGraphic(DIAMOND_HORIZ_GRAPHIC);
		damageAmount = GameData.attackNerfed ? 6 : 10;
		scale.set(1.5, 1.5); applyTightHitbox(0.65); scale.set(0, 0); alpha = 0;
		var angleRad:Float = localAngle * (Math.PI / 180.0);
		var scratchX:Float = 220.0 * Math.cos(angleRad);
		var scratchY:Float = 220.0 * Math.sin(angleRad);
		x = toFlixelX(scratchX) + offset.x; y = toFlixelY(scratchY) + offset.y;
		var bcx = (FlxG.width * 0.5) + scratchX;
		var bcy = (FlxG.height * 0.5) - scratchY;
		var scx = (state.soul != null) ? (state.soul.x + state.soul.width * 0.5) : FlxG.width * 0.5;
		var scy = (state.soul != null) ? (state.soul.y + state.soul.height * 0.5) : FlxG.height * 0.5;
		var dx = scx - bcx; var dy = scy - bcy;
		var dist = Math.sqrt(dx*dx + dy*dy); if (dist <= 0) dist = 1.0;
		dirX = dx / dist; dirY = dy / dist;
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
		x += dirX * step; y += dirY * step;
		if (alpha >= 0.35) checkSoulDamage();
		if (isOffScreen()) kill();
	}

	private function initChaosRing(localAngle:Float):Void
	{
		loadGraphic(SPADE_GRAPHIC);
		damageAmount = GameData.attackNerfed ? 6 : 10;
		scale.set(1.5, 1.5); applyTightHitbox(0.65); scale.set(0, 0); alpha = 0;
		color = 0xFFCCCCCC;
		var angleRad:Float = localAngle * (Math.PI / 180.0);
		var scratchX:Float = 220.0 * Math.cos(angleRad);
		var scratchY:Float = 220.0 * Math.sin(angleRad);
		x = toFlixelX(scratchX) + offset.x; y = toFlixelY(scratchY) + offset.y;
		var bcx = (FlxG.width * 0.5) + scratchX;
		var bcy = (FlxG.height * 0.5) - scratchY;
		var scx = (state.soul != null) ? (state.soul.x + state.soul.width * 0.5) : FlxG.width * 0.5;
		var scy = (state.soul != null) ? (state.soul.y + state.soul.height * 0.5) : FlxG.height * 0.5;
		var dx = scx - bcx; var dy = scy - bcy;
		var dist = Math.sqrt(dx*dx + dy*dy); if (dist <= 0) dist = 1.0;
		dirX = dx / dist; dirY = dy / dist;
		angle = Math.atan2(dy, dx) * (180.0 / Math.PI);
		ringTimer = 0; ringMoving = false; attackSpeed = 0;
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
			else if (ringTimer >= 2.2) { color = FlxColor.WHITE; ringMoving = true; }
			return;
		}
		var accel:Float = GameData.attackNerfed ? 10.0 : 15.0;
		attackSpeed += accel * elapsed;
		var step:Float = attackSpeed * SCRATCH_FPS * elapsed;
		x += dirX * step; y += dirY * step;
		checkSoulDamage();
		if (isOffScreen()) kill();
	}

	private function initQueenHead():Void
	{
		loadGraphicSafe("assets/costumes/attacks/queenHeads/start0.png", SPADE_GRAPHIC);
		scale.set(1.75, 1.75); applyTightHitbox(0.65);
		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 0; angle = 0;
		var spawnSide:Int = FlxG.random.int(1, 4);
		var sx:Float = 0; var sy:Float = 0;
		switch (spawnSide)
		{
			case 1: sx = FlxG.random.float(-260, 260); sy = 200;
			case 2: sx = FlxG.random.float(-260, 260); sy = -200;
			case 3: sx = -260; sy = FlxG.random.float(-140, 140);
			case 4: sx = 260;  sy = FlxG.random.float(-140, 140);
		}
		x = toFlixelX(sx) + offset.x; y = toFlixelY(sy) + offset.y;
		headPhase = "fade_in"; headTimer = 0; headStep = 0;
		alphaTween = FlxTween.tween(this, {alpha: 1.0}, 1.0, {ease: FlxEase.quadOut, onComplete: function(_) {
			if (!alive || !exists) return;
			headPhase = "laugh"; headTimer = 0; headStep = 0;
			loadGraphicSafe("assets/costumes/attacks/queenHeads/start1.png", SPADE_GRAPHIC);
			scale.set(1.75, 1.75);
			if (Assets.exists("assets/sounds/attacks/queenLaugh.wav"))
				FlxG.sound.play("assets/sounds/attacks/queenLaugh.wav", 0.75);
		}});
	}

	private function updateQueenHead(elapsed:Float):Void
	{
		checkSoulDamage();
		if (headPhase == "laugh")
		{
			headTimer += elapsed;
			if (headStep < 8)
			{
				var dur:Float = (headStep % 2 == 1) ? 0.15 : 0.1;
				if (headTimer >= dur)
				{
					headTimer -= dur; headStep++;
					if (headStep < 8)
					{
						loadGraphicSafe((headStep % 2 == 1)
							? "assets/costumes/attacks/queenHeads/start2.png"
							: "assets/costumes/attacks/queenHeads/start1.png", SPADE_GRAPHIC);
						scale.set(1.75, 1.75);
					}
				}
			}
			else
			{
				headPhase = "burst"; headTimer = 0; headStep = 0;
				headBulletDir = FlxG.random.float(0, 36);
			}
		}
		else if (headPhase == "burst")
		{
			var centerX:Float = x - offset.x + (frameWidth * 0.5);
			var centerY:Float = y - offset.y + (frameHeight * 0.5);
			for (i in 0...10)
			{
				if (manager != null) manager.spawnBullet("mini-head", headBulletDir, centerX, centerY);
				headBulletDir += 36.0;
			}
			headPhase = "explode"; headTimer = 0; headStep = 0;
			loadGraphicSafe("assets/costumes/attacks/queenHeads/explode0.png", SPADE_GRAPHIC);
			scale.set(1.75, 1.75);
			if (Assets.exists("assets/sounds/attacks/queenHeadExplosion.wav"))
				FlxG.sound.play("assets/sounds/attacks/queenHeadExplosion.wav", 0.75);
		}
		else if (headPhase == "explode")
		{
			headTimer += elapsed;
			if (headStep < 4)
			{
				if (headTimer >= 0.2)
				{
					headTimer -= 0.2; headStep++;
					if (headStep < 4)
					{
						loadGraphicSafe((headStep % 2 == 1)
							? "assets/costumes/attacks/queenHeads/explode1.png"
							: "assets/costumes/attacks/queenHeads/explode0.png", SPADE_GRAPHIC);
						scale.set(1.75, 1.75);
					}
				}
			}
			else
			{
				headPhase = "fade_out";
				alphaTween = FlxTween.tween(this, {alpha: 0.0}, 0.5, {ease: FlxEase.linear, onComplete: function(_) { kill(); }});
			}
		}
	}

	private function initMiniHead(bulletDir:Float):Void
	{
		loadMiniHeadFrame(1);
		scale.set(1.25, 1.25); applyTightHitbox(0.65);
		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 1.0; attackSpeed = 6.0;
		miniHeadFrame = 0; miniHeadAnimTimer = 0; miniHeadFading = false;
		angle = 0;
		var rad:Float = (bulletDir - 90.0) * (Math.PI / 180.0);
		dirX = Math.cos(rad); dirY = Math.sin(rad);
		x = (FlxG.width * 0.5) - (frameWidth * 0.5) + offset.x;
		y = (FlxG.height * 0.5) - (frameHeight * 0.5) + offset.y;
	}

	private function loadMiniHeadFrame(frameNum:Int):Void
	{
		loadGraphicSafe('assets/costumes/attacks/queenMiniHeads/${frameNum}.png', SPADE_GRAPHIC);
	}

	private function updateMiniHead(elapsed:Float):Void
	{
		if (miniHeadFading) return;
		if (attackSpeed > 0)
		{
			miniHeadAnimTimer += elapsed;
			if (miniHeadAnimTimer >= (1.0 / 15.0))
			{
				miniHeadAnimTimer = 0; miniHeadFrame++;
				loadMiniHeadFrame(1 + (miniHeadFrame % 8));
			}
			var step:Float = attackSpeed * SCRATCH_FPS * elapsed;
			x += dirX * step; y += dirY * step;
			var decel:Float = FlxG.random.float(0.01, 0.05) * SCRATCH_FPS * elapsed;
			attackSpeed = Math.max(0, attackSpeed - decel);
			checkSoulDamage();
			if (isOffScreen()) kill();
		}
		else
		{
			miniHeadFading = true;
			alphaTween = FlxTween.tween(this, {alpha: 0.0}, 1.0, {ease: FlxEase.quadIn, onComplete: function(_) { kill(); }});
		}
	}

	private function initAcid():Void
	{
		loadGraphicSafe(ACID_GRAPHIC, DIAMOND_GRAPHIC);
		scale.set(1.5, 1.5); applyTightHitbox(0.65);
		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 1.0;
		var scratchX:Float = FlxG.random.float(-132, 132);
		x = toFlixelX(scratchX) + offset.x;
		y = toFlixelY(320) + offset.y;
		var targetFlxY:Float = toFlixelY(-340) + offset.y;
		var dur:Float = GameData.attackNerfed ? 3.8 : 3.0;
		moveTween = FlxTween.tween(this, {y: targetFlxY}, dur, {ease: FlxEase.quadIn, onComplete: function(_) { kill(); }});
	}

	private function initBoot():Void
	{
		loadGraphicSafe(BOOT_GRAPHIC, SPADE_GRAPHIC);
		scale.set(3.0, 3.0); updateHitbox();
		damageAmount = GameData.attackNerfed ? 6 : 10;
		alpha = 1.0;
		var bootXOptions:Array<Float> = [-80, 0, 80];
		var scratchX:Float = FlxG.random.getObject(bootXOptions);
		x = toFlixelX(scratchX) + offset.x;
		y = toFlixelY(370) + offset.y;
		var yStep1:Float    = toFlixelY(280) + offset.y;
		var yWindup:Float   = toFlixelY(292) + offset.y;
		var yStep2:Float    = toFlixelY(-13)  + offset.y;
		var telegraphHold:Float = GameData.attackNerfed ? 0.65 : 0.55;
		var dropDuration:Float  = GameData.attackNerfed ? 0.22 : 0.18;
		moveTween = FlxTween.tween(this, {y: yStep1}, 0.15, {ease: FlxEase.quadOut, onComplete: function(_) {
			if (!alive || !exists) return;
			if (Assets.exists("assets/sounds/attacks/punch.wav"))
				FlxG.sound.play("assets/sounds/attacks/punch.wav", 0.75);
			moveTween = FlxTween.tween(this, {y: yWindup}, telegraphHold, {ease: FlxEase.sineInOut, onComplete: function(_) {
				if (!alive || !exists) return;
				moveTween = FlxTween.tween(this, {y: yStep2}, dropDuration, {ease: FlxEase.quadIn, onComplete: function(_) {
					if (!alive || !exists) return;
					if (Assets.exists("assets/sounds/attacks/impact.wav"))
						FlxG.sound.play("assets/sounds/attacks/impact.wav", 1.0);
					new FlxTimer().start(0.12, function(_) {
						if (!alive || !exists) return;
						alphaTween = FlxTween.tween(this, {alpha: 0.0}, 0.15, {ease: FlxEase.quadIn, onComplete: function(_) { kill(); }});
					});
				}});
			}});
		}});
	}

	private function initFlyingHead(dir:String):Void
	{
		headDir = dir;
		isDestructible = true;
		isPowerful = false;
		damageAmount = GameData.attackNerfed ? 8 : 12;

		loadGraphicSafe("assets/costumes/attacks/spamton/head.png", DIAMOND_HORIZ_GRAPHIC);
		scale.set(1.15, 1.15);
		applyTightHitbox(0.6);
		color = FlxColor.WHITE;
		alpha = 1.0;

		var b = getPlayBounds();
		switch (dir)
		{
			case "right":
				x = b.x - width * 0.5;
				y = FlxG.random.float(b.y + 16, b.bottom - height - 16);
				dirX = 1; dirY = 0;
			case "left":
				x = b.right - width * 0.5;
				y = FlxG.random.float(b.y + 16, b.bottom - height - 16);
				dirX = -1; dirY = 0;
			case "up":
				x = FlxG.random.float(b.x + 24, b.right - width - 24);
				y = b.bottom - height * 0.5;
				dirX = 0; dirY = -1;
			case "down":
				x = FlxG.random.float(b.x + 24, b.right - width - 24);
				y = b.y - height * 0.5;
				dirX = 0; dirY = 1;
		}

		attackSpeed = GameData.attackNerfed ? 55.0 : 72.0;
		headFired = false;
		headBurstTimer = 0.25;
		headBurstCount = 0;
		headBurstMax = 3;
		headBurstInterval = 0.65;
	}

	private function updateFlyingHead(elapsed:Float):Void
	{
		x += dirX * attackSpeed * elapsed;
		y += dirY * attackSpeed * elapsed;

		var b = getPlayBounds();
		if (dirX == 0)
			x = Math.max(b.x + 4, Math.min(b.right - width - 4, x));
		if (dirY == 0)
			y = Math.max(b.y + 4, Math.min(b.bottom - height - 4, y));

		checkSoulDamage();

		headBurstTimer += elapsed;
		if (headBurstTimer >= headBurstInterval && headBurstCount < headBurstMax)
		{
			headBurstTimer -= headBurstInterval;
			headBurstCount++;
			fireHeadBurst();
		}

		if (isOutsidePlayBounds(24)) kill();
	}

	private function fireHeadBurst():Void
	{
		if (manager == null) return;

		var cx:Float = x + width * 0.5;
		var cy:Float = y + height * 0.5;

		var scx:Float = (state.soul != null) ? state.soul.x + state.soul.width * 0.5 : (FlxG.width * 0.5);
		var scy:Float = (state.soul != null) ? state.soul.y + state.soul.height * 0.5 : (FlxG.height * 0.5);
		var baseAngle:Float = Math.atan2(scy - cy, scx - cx) * (180.0 / Math.PI);

		for (spread in [-15.0, 0.0, 15.0])
		{
			manager.spawnBullet("spamton-bullet", baseAngle + spread, cx, cy);
		}
	}

	private function initArmCannonBullet():Void
	{
		loadGraphic(DIAMOND_HORIZ_GRAPHIC);
		scale.set(1.25, 1.25);
		applyTightHitbox(0.6);
		color = 0xFFFF8844;
		alpha = 1.0;
		damageAmount = GameData.attackNerfed ? 10 : 15;
		isDestructible = true;
		isPowerful = true;

		var b = getPlayBounds();
		x = b.right - width * 0.5;
		y = FlxG.random.float(b.y + 16, b.bottom - height - 16);
		dirX = -1; dirY = 0;
		attackSpeed = GameData.attackNerfed ? 95.0 : 130.0;
	}

	private function initMailTruck(cargo:String):Void
	{
		truckCargo = cargo;
		isDestructible = (cargo == "head");
		damageAmount = GameData.attackNerfed ? 8 : 12;

		loadGraphicSafe("assets/costumes/attacks/spamton/truck.png", DIAMOND_HORIZ_GRAPHIC);
		scale.set(1.1, 1.1);
		applyTightHitbox(0.65);

		color = switch (cargo)
		{
			case "mail":  0xFFFFEEBB;
			case "head":  0xFFFF9999;
			case "bomb":  0xFFBBBBBB;
			default:      FlxColor.WHITE;
		};
		alpha = 1.0;

		var b = getPlayBounds();
		var laneRatio:Float = FlxG.random.getObject([0.22, 0.5, 0.78]);
		x = b.right - width * 0.5;
		y = b.y + (b.height * laneRatio) - (height * 0.5);
		dirX = -1; dirY = 0;
		attackSpeed = GameData.attackNerfed ? 80.0 : 108.0;
		localTime = 0;
		headFired = false;
	}

	private function updateMailTruck(elapsed:Float):Void
	{
		localTime += elapsed;
		x += dirX * attackSpeed * elapsed;

		checkSoulDamage();

		var b = getPlayBounds();
		var centerX:Float = x + width * 0.5;

		if (truckCargo == "bomb")
		{
			color = (Std.int(localTime / 0.18) % 2 == 0) ? 0xFFBBBBBB : 0xFFFF4444;
			if (!headFired && centerX <= b.x + b.width * 0.55)
			{
				headFired = true;
				if (manager != null)
				{
					var cy:Float = y + height * 0.5;
					for (i in 0...8)
					{
						manager.spawnBullet("spamton-bullet", i * 45.0, centerX, cy);
					}
					if (Assets.exists("assets/sounds/attacks/impact.wav"))
						FlxG.sound.play("assets/sounds/attacks/impact.wav", 0.8);
				}
				kill();
				return;
			}
		}

		if (isOutsidePlayBounds(16)) kill();
	}

	private function initChainedHeart(hard:Bool):Void
	{
		heartIsHard = hard;
		isDestructible = true;
		isPowerful = false;
		damageAmount = GameData.attackNerfed ? 8 : 12;
		heartHP = 20;

		loadGraphicSafe("assets/costumes/attacks/spamton/heart.png", DIAMOND_HORIZ_GRAPHIC);
		scale.set(1.25, 1.25);
		applyTightHitbox(0.65);
		color = 0xFFFF5588;
		alpha = 1.0;

		var b = getPlayBounds();
		x = b.x + (b.width * 0.5) - (width * 0.5);
		y = b.y + (b.height * 0.35) - (height * 0.5);

		heartBounceTimer  = 0;
		heartBounceDir    = FlxG.random.bool(50) ? 1 : -1;
		heartFireTimer    = 0.35;
		heartFireInterval = hard ? 0.9 : 1.3;
		heartPhase        = "bounce";
		attackSpeed       = hard ? 110.0 : 75.0;
	}

	private function initChainedHeartMini():Void
	{
		isDestructible = false;
		damageAmount   = GameData.attackNerfed ? 6 : 10;

		loadGraphicSafe("assets/costumes/attacks/spamton/heart.png", DIAMOND_HORIZ_GRAPHIC);
		scale.set(0.85, 0.85);
		applyTightHitbox(0.65);
		color = 0xFFFF88AA;
		alpha = 1.0;

		var b = getPlayBounds();
		var fromLeft:Bool = FlxG.random.bool(50);
		x = fromLeft ? (b.x + 8) : (b.right - width - 8);
		y = FlxG.random.float(b.y + 16, b.bottom - height - 16);

		dirX = fromLeft ? 1.0 : -1.0;
		dirY = 0;
		attackSpeed = 65.0;
	}

	private function updateChainedHeart(elapsed:Float):Void
	{
		if (heartPhase != "bounce") return;

		var b = getPlayBounds();
		heartBounceTimer += elapsed;
		x += heartBounceDir * attackSpeed * elapsed;

		if (heartBounceDir > 0 && x + width >= b.right - 6)
		{
			x = b.right - width - 6;
			heartBounceDir = -1;
			heartBounceTimer = 0;
		}
		else if (heartBounceDir < 0 && x <= b.x + 6)
		{
			x = b.x + 6;
			heartBounceDir = 1;
			heartBounceTimer = 0;
		}

		heartFireTimer += elapsed;
		if (heartFireTimer >= heartFireInterval)
		{
			heartFireTimer -= heartFireInterval;
			fireHeartFan();
		}

		checkSoulDamage();
	}

	private function fireHeartFan():Void
	{
		if (manager == null) return;
		var cx:Float = x + width * 0.5;
		var cy:Float = y + height * 0.5;

		var count:Int = heartIsHard ? 7 : 5;
		var spread:Float = heartIsHard ? 45.0 : 35.0;
		var startAngle:Float = 90.0 - (spread * (count - 1) * 0.5);
		for (i in 0...count)
		{
			manager.spawnBullet("heart-fan", startAngle + spread * i, cx, cy);
		}
	}

	private function initPipi():Void
	{
		isDestructible = true;
		damageAmount   = GameData.attackNerfed ? 6 : 10;

		loadGraphicSafe("assets/costumes/attacks/spamton/pipi.png", DIAMOND_HORIZ_GRAPHIC);
		scale.set(1.1, 1.1);
		applyTightHitbox(0.7);
		color = 0xFF5599FF;
		alpha = 1.0;

		var b = getPlayBounds();
		x = FlxG.random.float(b.x + 24, Math.max(b.x + 28, b.right - width - 24));
		y = b.y + 12;

		pipiVX = FlxG.random.float(-95, 95);
		pipiVY = 140.0;
		pipiHasFired = false;
		pipiBounceCooldown = 0;
		pipiTimeLived = 0;
	}

	private function updatePipi(elapsed:Float):Void
	{
		pipiTimeLived += elapsed;
		if (pipiBounceCooldown > 0) pipiBounceCooldown -= elapsed;

		x += pipiVX * elapsed;
		y += pipiVY * elapsed;

		var b = getPlayBounds();

		if (x < b.x)
		{
			x = b.x;
			pipiVX = Math.abs(pipiVX);
		}
		if (x + width > b.right)
		{
			x = b.right - width;
			pipiVX = -Math.abs(pipiVX);
		}
		if (y < b.y)
		{
			y = b.y;
			pipiVY = Math.abs(pipiVY);
		}
		if (y + height > b.bottom)
		{
			y = b.bottom - height;
			pipiVY = -Math.abs(pipiVY);
			if (pipiBounceCooldown <= 0)
			{
				pipiBounceCooldown = 0.35;
				firePipiMiniHeads();
			}
		}

		checkSoulDamage();

		if (pipiTimeLived > 6.5) kill();
	}

	private function firePipiMiniHeads():Void
	{
		if (manager == null) return;
		var cx:Float = x + width * 0.5;
		var cy:Float = y + height * 0.5;

		for (i in 0...6)
		{
			var ang:Float = -150.0 + i * (120.0 / 5.0);
			manager.spawnBullet("pipi-mini-head", ang, cx, cy);
		}
		if (Assets.exists("assets/sounds/attacks/impact.wav"))
			FlxG.sound.play("assets/sounds/attacks/impact.wav", 0.5);
	}

	private function initPipiMiniHead(angleDeg:Float):Void
	{
		damageAmount = GameData.attackNerfed ? 5 : 8;
		isDestructible = false;

		loadGraphicSafe("assets/costumes/attacks/spamton/head.png", DIAMOND_GRAPHIC);
		scale.set(0.65, 0.65);
		applyTightHitbox(0.6);
		color = 0xFF88CCFF;
		alpha = 1.0;

		var rad:Float = angleDeg * (Math.PI / 180.0);
		dirX = Math.cos(rad);
		dirY = Math.sin(rad);
		attackSpeed = 165.0;
	}

	private function initFacePart(kind:String, isSolo:Bool):Void
	{
		facePartKind   = kind;
		faceSolo       = isSolo;
		facePartAlive  = true;
		isDestructible = true;
		isPowerful     = false;
		damageAmount   = GameData.attackNerfed ? 6 : 10;

		facePartIndex = switch (kind)
		{
			case "eyes": 0;
			case "nose": 1;
			case "mouth": 2;
			default: 0;
		};
		facePartHP = (manager != null && manager.facePartHP.length > facePartIndex)
			? manager.facePartHP[facePartIndex]
			: 16;

		var b = getPlayBounds();
		loadGraphicSafe('assets/costumes/attacks/spamton/face_${kind}.png', DIAMOND_HORIZ_GRAPHIC);
		scale.set(1.0, 1.0);
		applyTightHitbox(0.7);
		color = FlxColor.WHITE;
		alpha = 1.0;

		var yRatio:Float = switch (kind)
		{
			case "eyes":  0.22;
			case "nose":  0.50;
			case "mouth": 0.78;
			default:      0.50;
		};

		x = b.right - width - 14;
		y = Math.max(b.y + 6, Math.min(b.bottom - height - 6, b.y + (b.height * yRatio) - (height * 0.5)));

		faceShootTimer    = FlxG.random.float(0.3, 0.75);
		faceShootInterval = 1.65;
	}

	private function updateFacePart(elapsed:Float):Void
	{
		if (!facePartAlive) return;

		checkSoulDamage();
		faceShootTimer += elapsed;

		var interval:Float = faceSolo ? faceShootInterval * 0.65 : faceShootInterval;
		if (faceShootTimer >= interval)
		{
			faceShootTimer -= interval;
			fireFaceBullets();
		}
	}

	private function fireFaceBullets():Void
	{
		if (manager == null) return;

		var cx:Float = x + width * 0.5;
		var cy:Float = y + height * 0.5;

		var scx:Float = (state.soul != null) ? state.soul.x + state.soul.width * 0.5 : (FlxG.width * 0.5);
		var scy:Float = (state.soul != null) ? state.soul.y + state.soul.height * 0.5 : (FlxG.height * 0.5);
		var baseAngle:Float = Math.atan2(scy - cy, scx - cx) * (180.0 / Math.PI);

		switch (facePartKind)
		{
			case "eyes":
				manager.spawnBullet("face-diamond", baseAngle - 10.0, cx, cy);
				manager.spawnBullet("face-diamond", baseAngle + 10.0, cx, cy);
			case "nose":
				manager.spawnBullet("face-diamond", baseAngle, cx, cy);
			case "mouth":
				for (i in 0...5)
				{
					manager.spawnBullet("face-diamond", baseAngle - 36.0 + i * 18.0, cx, cy);
				}
		}
	}

	private function initFaceDiamond(angleDeg:Float):Void
	{
		damageAmount   = GameData.attackNerfed ? 6 : 10;
		isDestructible = false;

		loadGraphic(DIAMOND_HORIZ_GRAPHIC);
		scale.set(0.85, 0.85);
		applyTightHitbox(0.65);
		color = 0xFFFFCCFF;
		alpha = 1.0;

		var rad:Float = angleDeg * (Math.PI / 180.0);
		dirX = Math.cos(rad);
		dirY = Math.sin(rad);
		attackSpeed = 155.0;
	}

	private function initNeoInhale():Void
	{
		makeGraphic(1, 1, FlxColor.TRANSPARENT);
		damageAmount = 0;
		isDestructible = false;
		visible = false;
		inhaleTimer = 0;
		x = -1000;
		y = -1000;
	}

	private function updateNeoInhale(elapsed:Float):Void
	{
		inhaleTimer += elapsed;

		if (state.soul != null && GameData.canMoveSoul)
		{
			var b = getPlayBounds();
			var pullStrength:Float = 65.0 * elapsed;
			state.soul.x = Math.min(
				state.soul.x + pullStrength,
				b.right - state.soul.width - 2
			);
		}

		if (inhaleTimer >= 2.8) kill();
	}

	private function initNeoFaceBullet():Void
	{
		damageAmount   = GameData.attackNerfed ? 10 : 16;
		isDestructible = true;
		isPowerful     = true;

		loadGraphicSafe("assets/costumes/attacks/spamton/head.png", DIAMOND_HORIZ_GRAPHIC);
		scale.set(1.25, 1.25);
		applyTightHitbox(0.6);
		color = 0xFFFF6688;
		alpha = 1.0;

		var b = getPlayBounds();
		x = b.right - width * 0.5;
		y = FlxG.random.float(b.y + 16, b.bottom - height - 16);
		dirX = -1; dirY = 0;
		attackSpeed = GameData.attackNerfed ? 95.0 : 130.0;
	}

	private function initHeartFan(angleDeg:Float):Void
	{
		damageAmount   = GameData.attackNerfed ? 6 : 10;
		isDestructible = false;

		loadGraphic(DIAMOND_GRAPHIC);
		scale.set(0.75, 0.75);
		applyTightHitbox(0.6);
		color = 0xFFFFAAAA;
		alpha = 1.0;

		var rad:Float = angleDeg * (Math.PI / 180.0);
		dirX = Math.cos(rad);
		dirY = Math.sin(rad);
		attackSpeed = 165.0;
	}

	private function initSpamtonBullet(angleDeg:Float):Void
	{
		damageAmount   = GameData.attackNerfed ? 6 : 10;
		isDestructible = false;

		loadGraphicSafe("assets/costumes/attacks/spamton/bullet.png", DIAMOND_HORIZ_GRAPHIC);
		scale.set(0.85, 0.85);
		applyTightHitbox(0.6);
		color = 0xFFFFCC66;
		alpha = 1.0;

		var rad:Float = angleDeg * (Math.PI / 180.0);
		dirX = Math.cos(rad);
		dirY = Math.sin(rad);
		attackSpeed = 160.0;
	}

	private function updateDirectional(elapsed:Float):Void
	{
		x += dirX * attackSpeed * elapsed;
		y += dirY * attackSpeed * elapsed;
	}

	private function checkSoulDamage():Void
	{
		if (state.soul == null || !state.soul.visible || state.soul.isInvulnerable)
			return;

		var hit:Bool = false;
		if (state.smashCutShiftPx != 0)
		{
			var origX:Float = state.soul.x;
			if (state.soul.y < state.smashCutSplitY)
			{
				state.soul.x = origX + state.smashCutShiftPx;
				if (overlaps(state.soul) && FlxG.pixelPerfectOverlap(this, state.soul))
					hit = true;
			}
			if (!hit && state.soul.y + state.soul.height > state.smashCutSplitY)
			{
				state.soul.x = origX - state.smashCutShiftPx;
				if (overlaps(state.soul) && FlxG.pixelPerfectOverlap(this, state.soul))
					hit = true;
			}
			state.soul.x = origX;
		}
		else
		{
			hit = overlaps(state.soul) && FlxG.pixelPerfectOverlap(this, state.soul);
		}

		if (hit)
		{
			state.damagePlayer(damageAmount);
			if (Assets.exists("assets/sounds/hurt.ogg"))
				FlxG.sound.play("assets/sounds/hurt.ogg");
			kill();
		}
	}

	override public function kill():Void
	{
		if (alphaTween != null) { alphaTween.cancel(); alphaTween = null; }
		if (moveTween  != null) { moveTween.cancel();  moveTween  = null; }
		if (scaleTween != null) { scaleTween.cancel(); scaleTween = null; }

		for (t in localTimers) if (t != null) t.cancel();
		localTimers = [];

		if ((attackType == "chained-heart//easy" || attackType == "chained-heart//hard") && heartHP <= 0)
		{
			var dmg:Int = Math.round(GameData.originalBossHealth * 0.03);
			GameData.enemyHealth = Math.max(1, GameData.enemyHealth - dmg);
			if (manager != null)
			{
				manager.spawningFinished = true;
				if (manager.bullets != null)
				{
					manager.bullets.forEachAlive(function(b:BattleBullet) {
						if (b.attackType == "chained-heart-mini")
							b.kill();
					});
				}
			}
		}

		super.kill();
	}
}