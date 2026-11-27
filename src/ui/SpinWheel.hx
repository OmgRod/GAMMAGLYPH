package ui;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import utils.GameData;

class SpinWheel extends FlxGroup
{
	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";

	public static final SEGMENTS:Array<String> = [
		"SABOTAGE HEAL",
		"TIME DILATION",
		"BULLET HELL EXTREME",
		"BUTTON SHUFFLE",
		"CRITICAL STRIKE",
		"SOUL INVERSION",
		"PANIC HEAL",
		"MAGNETIC SOUL"
	];

	private var wheelSprite:FlxSprite;
	private var pointerSprite:FlxSprite;

	private var bannerTitleText:FlxText;
	private var bannerDescText:FlxText;
	private var bannerY:Float = -80;
	private var bannerScale:Float = 1.0;
	private var bannerHue:Float = 0;
	private var bannerActive:Bool = false;

	private var isSpinning:Bool = false;
	private var wheelTime:Float = 0;
	private var speed:Float = 0;
	private var angleTracker:Float = 0;

	public var onTriggerBossHurt:Void->Void;
	public var onSendAttack:AttackType->Void;
	public var onWheelFinished:Void->Void;
	public var onCheckBattleEnd:Void->Void;

	public function new()
	{
		super();

		wheelSprite = new FlxSprite();
		wheelSprite.loadGraphic("assets/costumes/wheel.png");
		wheelSprite.updateHitbox();
		wheelSprite.screenCenter();
		wheelSprite.centerOrigin();
		wheelSprite.visible = false;
		add(wheelSprite);

		pointerSprite = new FlxSprite();
		pointerSprite.loadGraphic("assets/costumes/tri.png");
		pointerSprite.updateHitbox();
		pointerSprite.centerOrigin();
		pointerSprite.x = (FlxG.width * 0.5) + (wheelSprite.width * 0.5) - 16;
		pointerSprite.y = (FlxG.height * 0.5) - (pointerSprite.height * 0.5);
		pointerSprite.visible = false;
		add(pointerSprite);

		bannerTitleText = new FlxText(0, -80, FlxG.width, "", 28);
		bannerTitleText.font = FONT_MAIN;
		bannerTitleText.color = FlxColor.RED;
		bannerTitleText.alignment = CENTER;
		bannerTitleText.setBorderStyle(OUTLINE, FlxColor.BLACK, 2);
		bannerTitleText.visible = false;
		add(bannerTitleText);

		bannerDescText = new FlxText(0, -46, FlxG.width, "", 18);
		bannerDescText.font = FONT_MAIN;
		bannerDescText.color = FlxColor.RED;
		bannerDescText.alignment = CENTER;
		bannerDescText.setBorderStyle(OUTLINE, FlxColor.BLACK, 2);
		bannerDescText.visible = false;
		add(bannerDescText);
	}

	public function startSpin():Void
	{
		if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
			return;

		FlxTween.cancelTweensOf(wheelSprite.scale);
		FlxTween.cancelTweensOf(pointerSprite.scale);

		GameData.battlePhase = WHEEL;
		GameData.canMoveSoul = false;
		GameData.resetWheelModifiers();

		wheelTime = 0;
		speed = 0;
		angleTracker = 0;
		isSpinning = true;

		wheelSprite.scale.set(1, 1);
		wheelSprite.updateHitbox();
		wheelSprite.screenCenter();
		wheelSprite.centerOrigin();
		wheelSprite.angle = 0;
		wheelSprite.scale.set(0, 0);
		wheelSprite.visible = true;

		pointerSprite.scale.set(1, 1);
		pointerSprite.updateHitbox();
		pointerSprite.centerOrigin();
		pointerSprite.x = (FlxG.width * 0.5) + (wheelSprite.width * 0.5) - 8;
		pointerSprite.y = (FlxG.height * 0.5) - (pointerSprite.height * 0.5);
		pointerSprite.visible = true;

		bannerTitleText.visible = false;
		bannerDescText.visible = false;
		bannerActive = false;

		FlxTween.tween(wheelSprite.scale, {x: 1, y: 1}, 1.0, {ease: FlxEase.quadIn});
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (bannerActive)
		{
			var rainbowColor = FlxColor.fromHSB(bannerHue % 360, 1.0, 1.0);
			bannerTitleText.color = rainbowColor;
			bannerDescText.color = rainbowColor;

			bannerTitleText.y = bannerY;
			bannerTitleText.scale.set(bannerScale, bannerScale);
			bannerTitleText.screenCenter(FlxAxes.X);

			bannerDescText.y = bannerY + (34 * bannerScale);
			bannerDescText.scale.set(bannerScale, bannerScale);
			bannerDescText.screenCenter(FlxAxes.X);
		}

		if (!isSpinning)
			return;

		wheelTime += 100 * elapsed;
		var rad:Float = wheelTime * (Math.PI / 180);
		speed = 210 + (Math.sin(rad) * 150);

		var deltaAngle:Float = speed * elapsed;
		wheelSprite.angle -= deltaAngle;
		angleTracker += deltaAngle;

		if (angleTracker > (360 / 8))
		{
			FlxG.sound.play("assets/sounds/click.ogg");
			angleTracker -= (360 / 8);
		}

		var gamepad = FlxG.gamepads.lastActive;
		var clickedWheel:Bool = FlxG.mouse.justPressed && wheelSprite.overlapsPoint(FlxG.mouse.getWorldPosition());
		var pressedKey:Bool = FlxG.keys.justPressed.Z || FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.SPACE;
		var pressedPadA:Bool = (gamepad != null && gamepad.justPressed.A);

		if (clickedWheel || pressedKey || pressedPadA)
		{
			stopSpin();
		}
	}

	private function stopSpin():Void
	{
		isSpinning = false;

		FlxTween.cancelTweensOf(wheelSprite.scale);
		FlxTween.cancelTweensOf(pointerSprite.scale);

		var scratchDirection:Float = 90 + wheelSprite.angle;
		var normalized:Float = ((180 - scratchDirection) % 360 + 360) % 360;
		var winningIndex:Int = Std.int(Math.floor(normalized / (360 / 8))) + 1;
		GameData.winningIndex = winningIndex;

		var descriptionLine:String = applySliceEffect(winningIndex);

		showResultBanner(SEGMENTS[winningIndex - 1], descriptionLine);

		FlxG.sound.play("assets/sounds/wheelWin.ogg");

		FlxTween.tween(pointerSprite.scale, {x: 0, y: 0}, 0.5, {ease: FlxEase.quadIn});
		FlxTween.tween(wheelSprite.scale, {x: 0, y: 0}, 1.0, {
			ease: FlxEase.quadIn,
			onComplete: function(_)
			{
				GameData.canMoveSoul = true;

				new FlxTimer().start(2.0, function(_)
				{
					wheelSprite.visible = false;
					pointerSprite.visible = false;

					if (GameData.battlePhase != VICTORY && GameData.battlePhase != GAME_OVER && !GameData.attackOnHold)
					{
						if (onWheelFinished != null)
							onWheelFinished();
					}
				});
			}
		});
	}

	private function showResultBanner(title:String, description:String):Void
	{
		FlxTween.cancelTweensOf(this);

		bannerTitleText.text = title;
		bannerDescText.text = description;

		bannerY = -80;
		bannerScale = 1.0;
		bannerHue = 0;
		bannerActive = true;

		bannerTitleText.visible = true;
		bannerDescText.visible = true;

		FlxTween.tween(this, {bannerY: 36}, 0.5, {ease: FlxEase.quadOut});

		FlxTween.tween(this, {bannerHue: 360}, 2.0, {
			ease: FlxEase.linear,
			onComplete: function(_)
			{
				FlxTween.tween(this, {bannerScale: 0}, 1.0, {
					ease: FlxEase.quadIn,
					onComplete: function(_)
					{
						bannerActive = false;
						bannerTitleText.visible = false;
						bannerDescText.visible = false;
					}
				});
			}
		});
	}

	private function applySliceEffect(index:Int):String
	{
		switch (index)
		{
			case 1:
				var healAmt = Math.round(GameData.originalBossHealth / 5);
				GameData.enemyHealth += healAmt;
				GameData.playerLostDamage = true;
				return 'Healed boss by ${healAmt} HP.';

			case 2:
				GameData.attackNerfed = true;
				return "Next attack nerfed.";

			case 3:
				GameData.attackOnHold = true;
				new FlxTimer().start(4.0, function(_)
				{
					GameData.attackOnHold = false;
					if (onSendAttack != null)
						onSendAttack(IMPOSSIBLE);
				});
				return "Shipping an IMPOSSIBLE attack!";

			case 4:
				GameData.attackOnHold = true;
				new FlxTimer().start(4.0, function(_)
				{
					GameData.attackOnHold = false;
					if (onSendAttack != null)
						onSendAttack(RANDOM_BUTTONS);
				});
				return "Shows helpful buttons across the screen.";

			case 5:
				var dmgAmt = Math.round(GameData.originalBossHealth / 5);
				GameData.enemyHealth -= dmgAmt;
				if (onTriggerBossHurt != null) onTriggerBossHurt();
				if (onCheckBattleEnd != null) onCheckBattleEnd();
				return 'Dealt ${dmgAmt} HP against enemy.';

			case 6:
				GameData.invertControls = true;
				return "Controls inverted for the next attack.";

			case 7:
				GameData.playerHealth = Math.min(GameData.maxPlayerHealth, GameData.playerHealth + 30);
				return "Healed player by 30 HP.";

			case 8:
				GameData.magneticSoul = true;
				return "Haven't shipped this one yet... :(";

			default:
				return "";
		}
	}
}