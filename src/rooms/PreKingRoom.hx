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
				text: "* Kris,<wait=0.3> we have finally reached the top!",
				character: "ral",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Beyond this point lies King...<wait=0.4> a foe of pure terror!",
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
								text: "* ...Wait,<wait=0.2> why is his intro sprite just a giant red question mark?",
								character: "ral",
								mood: "surprised1",
								delay: 0.03 + (1 / 30)
							},
							{
								text: "* Ummm...<wait=0.3> please pretend he looks intimidating!<wait=0.5><br>Here he comes!",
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
				text: '* So... you must be the so-called<wait=0.5> "LIGHTERS"<wait=0.2>..?',
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* ...",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Do not look at me like that.",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Yes, I am a giant red question mark.",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* It is a... <wait=0.3> very intimidating fashion statement in the Dark World!",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* ...What do you mean it looks like a placeholder?!",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Well..-",
				character: "sus",
				mood: "happy",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* SILENCE!",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* I WILL SHOW YOU JUST HOW GENUINE MY TERROR IS!",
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
