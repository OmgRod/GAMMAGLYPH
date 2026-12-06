package rooms;

import flixel.FlxG;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import openfl.utils.Assets;
import states.WalkingState;

class JevilRoom extends BaseRoom
{
	private static inline var JEVIL_BASE_X:Float = 685;
	private static inline var JEVIL_BASE_Y:Float = 416;
	private static inline var REVEAL_SOUND:String = "assets/sounds/dramatic.ogg";

	private var fadeTween:FlxTween;
	private var revealTimer:FlxTimer;
	private var cutsceneStarted:Bool = false;
	private var currentRoomScale:Float = 1.0;
	private var isSpinning:Bool = false;
	private var spinTimer:Float = 0;
	private var jevilAnimTimer:Float = 0;
	private var jevilFrame:Int = 1;

	public function new()
	{
		super();
	}

	override public function onEnter(state:WalkingState):Void
	{
		WalkingState.canWalk = false;
		cutsceneStarted = false;
		isSpinning = false;
		spinTimer = 0;
		jevilAnimTimer = 0;
		jevilFrame = 1;

		state.kris.isWalking = false;
		state.kris.resetPose("down");
		state.syncRoomPositions();

		setupNpc(state, "assets/costumes/enemies/map/jevil/1.png", JEVIL_BASE_X, JEVIL_BASE_Y);
		if (npcSprite != null)
		{
			npcSprite.scale.set(state.roomScale * 2.0, state.roomScale * 2.0);
			npcSprite.updateHitbox();
			npcSprite.alpha = 0.0;
			npcSprite.visible = true;
		}

		if (state.dialogueBox != null)
		{
			state.dialogueBox.setPositionTop(true);
		}

		cutsceneStarted = true;
		runBatchOne(state);
	}

	private function runBatchOne(state:WalkingState):Void
	{
		if (!cutsceneStarted || state.dialogueBox == null)
			return;

		state.dialogueBox.start([
			{
				text: "dialogue.jevil.ralsei1",
				character: "ral",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.ralsei2",
				character: "ral",
				mood: "surprised",
				delay: 0.025 + (1 / 30)
			}
		], function()
		{
			if (!cutsceneStarted)
				return;
			isSpinning = true;
			spinTimer = 0;
			runBatchTwo(state);
		});
	}

	private function runBatchTwo(state:WalkingState):Void
	{
		playRevealSound();

		state.dialogueBox.start([
			{
				text: "dialogue.jevil.susie1",
				character: "ral",
				mood: "shocked",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.ralsei3",
				character: "ral",
				mood: "surprised",
				delay: 0.025 + (1 / 30)
			}
		], function()
		{
			if (!cutsceneStarted)
				return;

			playRevealSound();
			if (npcSprite != null)
			{
				npcSprite.visible = true;
				npcSprite.alpha = 0.0;

				fadeTween = FlxTween.tween(npcSprite, {alpha: 1.0}, 3.5, {
					ease: FlxEase.quadOut,
					onComplete: function(_)
					{
						if (cutsceneStarted)
						{
							runBatchThree(state);
						}
					}
				});
			}
		});
	}

	private function runBatchThree(state:WalkingState):Void
	{
		state.dialogueBox.start([
			{
				text: "dialogue.jevil.jevil1",
				character: "jok",
				mood: "",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.jevil2",
				character: "jok",
				mood: "",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.jevil3",
				character: "jok",
				mood: "",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.jevil4",
				character: "jok",
				mood: "",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.jevil5",
				character: "jok",
				mood: "",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.ralsei4",
				character: "ral",
				mood: "surprised1",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.susie2",
				character: "sus",
				mood: "happy",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.jevil6",
				character: "jok",
				mood: "",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.jevil.jevil7",
				character: "jok",
				mood: "",
				delay: 0.025 + (1 / 30)
			}
		], function()
		{
			if (!cutsceneStarted)
				return;

			isSpinning = false;
			FlxG.save.flush();
			if (state.dialogueBox != null)
			{
				state.dialogueBox.setPositionTop(false);
			}
			if (state.kris != null)
			{
				state.kris.useCenterLock = true;
			}
			startBattle(state, "jevil");
		});
	}

	private function playRevealSound():Void
	{
		if (Assets.exists(REVEAL_SOUND))
		{
			FlxG.sound.play(REVEAL_SOUND);
		}
	}

	override public function onScale(state:WalkingState, roomScale:Float):Void
	{
		currentRoomScale = roomScale;
		if (npcSprite != null)
		{
			npcSprite.scale.set(roomScale * 2.0, roomScale * 2.0);
			npcSprite.updateHitbox();
		}
	}

	override public function onUpdate(state:WalkingState, elapsed:Float):Void
	{
		WalkingState.canWalk = false;

		jevilAnimTimer += elapsed;
		if (jevilAnimTimer >= 0.12)
		{
			jevilAnimTimer -= 0.12;
			jevilFrame = (jevilFrame % 8) + 1;
			var framePath = 'assets/costumes/enemies/map/jevil/${jevilFrame}.png';
			if (npcSprite != null && Assets.exists(framePath))
			{
				npcSprite.loadGraphic(framePath);
				npcSprite.scale.set(state.roomScale * 2.0, state.roomScale * 2.0);
				npcSprite.updateHitbox();
			}
		}

		if (isSpinning)
		{
			spinTimer += elapsed;
			var angleRad:Float = (spinTimer * 50.0) * (Math.PI / 180.0);
			var roomCenterX:Float = 480.0;
			var roomCenterY:Float = 500.0;

			var prevX:Float = state.playerX;
			var prevY:Float = state.playerY;

			state.playerX = roomCenterX + (200.0 * Math.sin(angleRad));
			state.playerY = 480 + (40.0 * Math.cos(angleRad));

			var dx = state.playerX - prevX;
			var dy = state.playerY - prevY;

			state.kris.isWalking = true;
			if (Math.abs(dx) > Math.abs(dy))
			{
				state.kris.lastDir = (dx > 0) ? "right" : "left";
			}
			else
			{
				state.kris.lastDir = (dy > 0) ? "down" : "up";
			}
		}
	}

	override public function onExit(state:WalkingState):Void
	{
		cutsceneStarted = false;
		isSpinning = false;

		if (state.dialogueBox != null)
		{
			state.dialogueBox.setPositionTop(false);
		}

		if (state.kris != null)
		{
			state.kris.useCenterLock = true;
		}

		if (fadeTween != null)
		{
			fadeTween.cancel();
			fadeTween = null;
		}
		if (revealTimer != null)
		{
			revealTimer.cancel();
			revealTimer = null;
		}
		super.onExit(state);
	}
}
