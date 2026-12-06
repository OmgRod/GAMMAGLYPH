package rooms;

import flixel.FlxG;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import states.WalkingState;

class PreKingRoom extends BaseRoom
{
	private static inline var KING_BASE_X:Float = 400;
	private static inline var KING_BASE_Y:Float = 120;

	private var cutsceneTimer:FlxTimer;
	private var kingFadeTween:FlxTween;

	public function new()
	{
		super();
	}

	override public function onEnter(state:WalkingState):Void
	{
		cutsceneTimer = new FlxTimer();
		setupNpc(state, "assets/costumes/enemies/map/king.png", KING_BASE_X, KING_BASE_Y);
	}

	override public function onExit(state:WalkingState):Void
	{
		if (cutsceneTimer != null)
		{
			cutsceneTimer.cancel();
			cutsceneTimer = null;
		}
		if (kingFadeTween != null)
		{
			kingFadeTween.cancel();
			kingFadeTween = null;
		}
		super.onExit(state);
	}

	public function triggerCutscene(state:WalkingState):Void
	{
		WalkingState.canWalk = false;

		state.dialogueBox.start([
			{
				text: "dialogue.pre_king.ralsei1",
				character: "ral",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.pre_king.ralsei2",
				character: "ral",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			}
		], function()
		{
			npcOffsetX = 0;
			npcOffsetY = 0;
			if (npcSprite != null)
			{
				npcSprite.visible = true;
				npcSprite.alpha = 0.0;
			}
			FlxG.sound.play("assets/sounds/dramatic.ogg");

			if (npcSprite != null)
			{
				kingFadeTween = FlxTween.tween(npcSprite, {alpha: 1.0}, 3.5, {
					ease: FlxEase.quadOut,
					onComplete: function(_)
					{
						state.dialogueBox.start([
							{
								text: "dialogue.pre_king.ralsei3",
								character: "ral",
								mood: "surprised1",
								delay: 0.03 + (1 / 30)
							},
							{
								text: "dialogue.pre_king.ralsei4",
								character: "ral",
								mood: "surprised2",
								delay: 0.025 + (1 / 30)
							}
						], function()
						{
							runMoveKingSequence(state, 3);
						});
					}
				});
			}
		});
	}

	private function runMoveKingSequence(state:WalkingState, stepsRemaining:Int):Void
	{
		if (stepsRemaining <= 0)
		{
			cutsceneTimer.start(1.0, function(_)
			{
				startKingPostMoveDialogue(state);
			});
			return;
		}

		if (npcSprite == null)
			return;

		var kingCenterX:Float = npcSprite.x + (npcSprite.width / 2);
		var kingCenterY:Float = npcSprite.y + (npcSprite.height / 2);
		var krisCenterX:Float = state.kris.sprite.x + (state.kris.sprite.width / 2);
		var krisCenterY:Float = state.kris.sprite.y + (state.kris.sprite.height / 2);

		var dx:Float = krisCenterX - kingCenterX;
		var dy:Float = krisCenterY - kingCenterY;
		var dist:Float = Math.sqrt(dx * dx + dy * dy);

		cutsceneTimer.start(1.5, function(_)
		{
			if (dist > 0)
			{
				npcOffsetX += (dx / dist) * 25;
				npcOffsetY += (dy / dist) * 25;
				state.syncRoomPositions();
			}
			FlxG.sound.play("assets/sounds/attacks/impact.wav");
			runMoveKingSequence(state, stepsRemaining - 1);
		});
	}

	private function startKingPostMoveDialogue(state:WalkingState):Void
	{
		state.dialogueBox.start([
			{
				text: "dialogue.pre_king.king1",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.pre_king.king2",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.pre_king.king3",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.pre_king.king4",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.pre_king.king5",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.pre_king.king6",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.pre_king.ralsei5",
				character: "sus",
				mood: "happy",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.pre_king.king7",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "dialogue.pre_king.king8",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			}
		], function()
		{
			startBattle(state, "king");
		});
	}
}
