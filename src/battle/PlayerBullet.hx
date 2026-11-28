package battle;

import flixel.FlxG;
import flixel.FlxSprite;
import openfl.utils.Assets;

class PlayerBullet extends FlxSprite
{
	private static inline var BASIC_GRAPHIC:String = "assets/costumes/attacks/yellowBulletBasic.png";
	private static inline var CHARGED_GRAPHIC:String = "assets/costumes/attacks/yellowBulletCharged.png";

	public var isCharged:Bool = false;
	public var speed:Float = 600.0;
	public var damageAmount:Float = 10.0;
	public var maxRight:Float = 640.0;

	public function new(spawnX:Float, spawnY:Float, charged:Bool = false, ?boxRight:Float = 640.0)
	{
		super(spawnX, spawnY);
		this.isCharged = charged;
		this.maxRight = boxRight;

		if (charged)
		{
			if (Assets.exists(CHARGED_GRAPHIC))
			{
				loadGraphic(CHARGED_GRAPHIC);
			}
			else
			{
				makeGraphic(40, 36, 0xFFFFF040);
			}
			scale.set(1.2, 1.2);
			updateHitbox();
			setSize(width * 0.85, height * 0.85);
			centerOffsets();
			speed = 700.0;
			damageAmount = 35.0;
		}
		else
		{
			if (Assets.exists(BASIC_GRAPHIC))
			{
				loadGraphic(BASIC_GRAPHIC);
			}
			else
			{
				makeGraphic(24, 24, 0xFFFFEE00);
			}
			scale.set(1.2, 1.2);
			updateHitbox();
			setSize(width * 0.8, height * 0.8);
			centerOffsets();
			speed = 600.0;
			damageAmount = 10.0;
		}
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!alive || !exists)
			return;

		x += speed * elapsed;

		if (x > maxRight || x > FlxG.width + 50)
		{
			kill();
		}
	}
}
