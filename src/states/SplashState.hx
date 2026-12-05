package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.input.gamepad.FlxGamepad;
import flixel.sound.FlxSound;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import utils.Cursor;

class SplashState extends FlxState
{
	private var splashBG:FlxSprite;
	private var splashLogo:FlxSprite;
	private var splashSound:FlxSound;
	private var isShaking:Bool = false;
	private var skipped:Bool = false;

	override public function create():Void
	{
		super.create();
		bgColor = flixel.util.FlxColor.BLACK;

		splashBG = new FlxSprite();
		splashBG.loadGraphic("assets/costumes/splash/creator.png");
		splashBG.alpha = 0;
		add(splashBG);

		FlxTween.tween(splashBG, {alpha: 1}, 5 / 3, {
			onComplete: (_) -> {
				new FlxTimer().start(2, (_) -> {
					FlxTween.tween(splashBG, {alpha: 0}, 1, {
						onComplete: (_) -> {
							new FlxTimer().start(1, (_) -> {
						splashLogo = new FlxSprite();
						splashLogo.loadGraphic("assets/costumes/splash/logoTransparent.png");
						splashLogo.screenCenter();
						splashLogo.alpha = 0;
						add(splashLogo);

						splashSound = FlxG.sound.play("assets/sounds/splash/splash.ogg");

						FlxTween.tween(splashLogo, {alpha: 1}, 2.5, {
							onComplete: (_) -> {
								new FlxTimer().start(1.5, (_) -> {
									isShaking = true;
									FlxTween.tween(splashLogo, {alpha: 0}, 5, {
										onComplete: (_) -> {
											isShaking = false;
											new FlxTimer().start(1, (_) -> {
												goToTitle();
											});
										}
									});
								});
							}
						});
						});
						}
					});
				});
			}
		});
	}

	private function goToTitle():Void
	{
		if (skipped)
			return;

		skipped = true;
		isShaking = false;

		FlxTween.globalManager.clear();
		FlxTimer.globalManager.clear();

		if (splashSound != null && splashSound.playing)
		{
			splashSound.stop();
		}

		FlxG.switchState(() -> new TitleState());
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		var pad:FlxGamepad = FlxG.gamepads.lastActive;
		var skipInput:Bool = Cursor.justPressed
			|| FlxG.keys.justPressed.ENTER
			|| (pad != null && pad.justPressed.A);

		if (skipInput)
		{
			goToTitle();
			return;
		}

		if (isShaking && splashLogo != null)
		{
			splashLogo.x += FlxG.random.int(-5, 5);
			splashLogo.y += FlxG.random.int(-5, 5);
		}
	}
}