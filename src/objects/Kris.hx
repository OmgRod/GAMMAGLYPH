package objects;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.util.FlxColor;

class Kris extends FlxGroup
{
	private static inline var SPRITE_SCALE:Float = 1.6;
	private static inline var HITBOX_SCALE:Float = 0.85;

	public var sprite:FlxSprite;
	public var hitbox:FlxSprite;

	public var worldType:String = "dark";
	public var lastDir:String = "down";
	public var isWalking:Bool = false;
	public var useCenterLock:Bool = true;
	public var customX:Float = 0;
	public var customY:Float = 0;

	private var frame:Int = 0;
	private var animTimer:Float = 0;
	private var loadedTextureKey:String = "";
	private var lastHitboxW:Int = 0;
	private var lastHitboxH:Int = 0;

	public function new()
	{
		super();

		sprite = new FlxSprite();
		add(sprite);

		hitbox = new FlxSprite();
		hitbox.alpha = 0.0;
		add(hitbox);

		refreshCostume();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (isWalking)
		{
			animTimer += elapsed;
			if (animTimer >= 0.1)
			{
				animTimer -= 0.1;
				frame = (frame + 1) % 4;
			}
		}
		else
		{
			frame = 0;
			animTimer = 0;
		}

		refreshCostume();
	}

	public function resetPose(?dir:String = "down"):Void
	{
		lastDir = dir;
		frame = 0;
		animTimer = 0;
		isWalking = false;
		refreshCostume();
	}

	public function setDebugHitboxVisible(visible:Bool):Void
	{
		hitbox.alpha = visible ? 0.55 : 0.0;
	}

	public function setPosition(newX:Float, newY:Float):Void
	{
		customX = newX;
		customY = newY;
		sprite.x = newX;
		sprite.y = newY;
		hitbox.x = sprite.x + (sprite.width - hitbox.width) / 2;
		hitbox.y = sprite.y + (sprite.height - hitbox.height) / 2;
	}

	private function refreshCostume():Void
	{
		var frameNum:Int = 1 + (frame % 4);
		var path:String = 'assets/costumes/kris/map/${worldType}_${lastDir}_${frameNum}.png';

		if (path != loadedTextureKey)
		{
			loadedTextureKey = path;
			sprite.loadGraphic(path);
			sprite.scale.set(SPRITE_SCALE, SPRITE_SCALE);
			sprite.updateHitbox();
		}

		if (useCenterLock)
		{
			sprite.x = (FlxG.width - sprite.width) / 2;
			sprite.y = (FlxG.height - sprite.height) / 2;
		}
		else
		{
			sprite.x = customX;
			sprite.y = customY;
		}

		var targetW:Int = Std.int(Math.max(1, Math.round(sprite.width * HITBOX_SCALE)));
		var targetH:Int = Std.int(Math.max(1, Math.round(sprite.height * HITBOX_SCALE)));

		if (targetW != lastHitboxW || targetH != lastHitboxH)
		{
			lastHitboxW = targetW;
			lastHitboxH = targetH;
			hitbox.makeGraphic(targetW, targetH, FlxColor.LIME);
		}

		hitbox.x = sprite.x + (sprite.width - hitbox.width) / 2;
		hitbox.y = sprite.y + (sprite.height - hitbox.height) / 2;
	}
}