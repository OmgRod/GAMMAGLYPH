package objects;

import flixel.FlxSprite;
import openfl.utils.Assets;

enum BossAnimState
{
	IDLE;
	LAUGH;
	HURT;
}

class BossSprite extends FlxSprite
{
	public var bossId:String;
	public var animState:BossAnimState = IDLE;
	public var anchorCenterX:Float = 555;
	public var anchorBottomY:Float = 285;
	public var spriteScale:Float = 1.0;

	private var idleFrames:Int = 4;
	private var laughFrames:Int = 2;
	private var hurtFrames:Int = 1;

	private var frameIndex:Int = 1;
	private var animTimer:Float = 0;
	private var loopsRemaining:Int = 0;
	private var tennaTickCounter:Int = 0;
	private var stateDurationTimer:Float = 0;
	private var loadedKey:String = "";

	public function new(bossId:String, anchorCenterX:Float = 555, anchorBottomY:Float = 285)
	{
		super();
		this.bossId = bossId;
		this.anchorCenterX = anchorCenterX;
		this.anchorBottomY = anchorBottomY;
		configureFrameCounts();
		playIdle();
	}

	private function configureFrameCounts():Void
	{
		switch (bossId)
		{
			case "jevil":
				idleFrames = 8;
				laughFrames = 4;
				hurtFrames = 1;
			case "king":
				idleFrames = 5;
				laughFrames = 2;
				hurtFrames = 1;
			case "queen":
				idleFrames = 4;
				laughFrames = 4;
				hurtFrames = 4;
			case "spamton":
				idleFrames = 3;
				laughFrames = 1;
				hurtFrames = 1;
			case "tenna":
				idleFrames = 93;
				laughFrames = 7;
				hurtFrames = 82;
			default:
				idleFrames = 1;
				laughFrames = 1;
				hurtFrames = 1;
		}
	}

	public function playIdle():Void
	{
		animState = IDLE;
		frameIndex = 1;
		animTimer = 0;
		stateDurationTimer = 0;
		refreshFrame();
	}

	public function playLaugh(duration:Float = 1.2):Void
	{
		animState = LAUGH;
		frameIndex = 1;
		animTimer = 0;
		if (bossId == "tenna")
		{
			stateDurationTimer = 0;
			loopsRemaining = 3;
			tennaTickCounter = 0;
		}
		else
		{
			stateDurationTimer = duration;
			loopsRemaining = 0;
		}
		refreshFrame();
	}

	public function playHurt(duration:Float = 0.6):Void
	{
		animState = HURT;
		frameIndex = 1;
		animTimer = 0;
		if (bossId == "tenna")
		{
			stateDurationTimer = 0;
			loopsRemaining = 1;
		}
		else
		{
			stateDurationTimer = duration;
			loopsRemaining = 0;
		}
		refreshFrame();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (stateDurationTimer > 0)
		{
			stateDurationTimer -= elapsed;
			if (stateDurationTimer <= 0)
			{
				playIdle();
				return;
			}
		}

		if (bossId == "tenna")
		{
			if (animState == LAUGH)
			{
				tennaTickCounter++;
				if (tennaTickCounter < 2)
					return;
				tennaTickCounter = 0;
			}
			var maxFrames:Int = getMaxFramesForState();
			if (maxFrames > 1)
			{
				if (frameIndex >= maxFrames)
				{
					if (animState != IDLE && loopsRemaining > 0)
					{
						loopsRemaining--;
						if (loopsRemaining <= 0)
						{
							playIdle();
							return;
						}
					}
					frameIndex = 1;
				}
				else
				{
					frameIndex++;
				}
				refreshFrame();
			}
			return;
		}

		var frameDelay:Float = (animState == IDLE) ? 0.14 : 0.1;
		animTimer += elapsed;
		if (animTimer >= frameDelay)
		{
			animTimer -= frameDelay;
			var maxFrames:Int = getMaxFramesForState();
			if (maxFrames > 1)
			{
				frameIndex = (frameIndex % maxFrames) + 1;
				refreshFrame();
			}
		}
	}

	private function getMaxFramesForState():Int
	{
		return switch (animState)
		{
			case IDLE: idleFrames;
			case LAUGH: laughFrames;
			case HURT: hurtFrames;
		};
	}

	public function setSpriteScale(newScale:Float):Void
	{
		this.spriteScale = newScale;
		scale.set(spriteScale, spriteScale);
		updateHitbox();
		x = anchorCenterX - (width * 0.5);
		y = anchorBottomY - height;
	}

	private function refreshFrame():Void
	{
		var path:String = switch (animState)
		{
			case IDLE:
				'assets/costumes/enemies/battle/${bossId}/idle${frameIndex}.png';
			case LAUGH:
				'assets/costumes/enemies/battle/${bossId}/laugh${frameIndex}.png';
			case HURT:
				(hurtFrames == 1)
					? 'assets/costumes/enemies/battle/${bossId}/hurt.png'
					: 'assets/costumes/enemies/battle/${bossId}/hurt${frameIndex}.png';
		};

		if (!Assets.exists(path))
		{
			path = 'assets/costumes/enemies/battle/${bossId}/idle1.png';
		}

		if (path != loadedKey)
		{
			loadedKey = path;
			loadGraphic(path);
		}

		scale.set(spriteScale, spriteScale);
		updateHitbox();

		x = anchorCenterX - (width * 0.5);
		y = anchorBottomY - height;
	}
}