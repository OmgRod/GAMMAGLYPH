package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import flixel.FlxG;
import openfl.utils.Assets;
import states.BattleState;
import ui.SpeechBubble.BubbleSize;

class JevilFight extends BaseFight
{
	private static inline var SOUND_CHAOS:String = "assets/sounds/voiceclips/jevilChaos.wav";
	private static inline var SOUND_ANYTHING:String = "assets/sounds/voiceclips/jevilAnything.wav";
	private static inline var SOUND_OH:String = "assets/sounds/attacks/jevilOh.wav";

	public function new()
	{
		super();
	}

	override public function getConfig():BossConfig
	{
		return {
			id: "jevil",
			name: "Jevil",
			maxHealth: 3400,
			defaultPlayerHealth: 90,
			musicPath: "assets/sounds/battle/jevil.ogg",
			spriteScale: 2.0,
			initialAttack: "chaos-ring",
			extremeAttack: "impossible",
			soulMode: "red",
			attacks: [
				{ id: "diamond-vertical",  weight: 70 },
				{ id: "spades-horizontal", weight: 50 },
				{ id: "spades-wavy",       weight: 50 },
				{ id: "chaos-ring",        weight: 80 },
				{ id: "scythe",            weight: 80 },
				{ id: "diamond-target",    weight: 75 }
			]
		};
	}

	override public function onAttackStart(state:BattleState, attackId:String):Void
	{
		if (attackId == "random-buttons")
			return;

		var text:String = "";
		var size:BubbleSize = MEDIUM;

		if (attackId == "impossible")
		{
			playVoice(SOUND_CHAOS);
			text = "NO MORE TURNS! NO MORE GAMES! DIE, DIE!";
			size = SMALL;
		}
		else
		{
			switch (state.roundCount)
			{
				case 1:
					playVoice(SOUND_CHAOS);
					text = "CHAOS, CHAOS, CATCH ME IF YOU CAN!";
					size = MEDIUM;
				case 2:
					text = "SHALL WE PLAY THE RING-AROUND?";
					size = SMALL;
				case 3:
					text = "MY HEARTS GO OUT TO ALL YOU SINNERS!";
					size = MEDIUM;
				case 4:
					text = "PIIP PIIP, LET'S RIDE THE CAROUSEL GAME.";
					size = MEDIUM;
				case 5:
					text = "HEE HEE, HAVING FUN!? JOIN THE CLUB!";
					size = MEDIUM;
				case 6:
					playVoice(SOUND_ANYTHING);
					text = "HEARTS, DIAMONDS, I CAN DO ANYTHING!";
					size = SMALL;
				case 7:
					text = "WHO KEEPS SPINNING THE WORLD AROUND?";
					size = MEDIUM;
				case 8:
					text = "YOU KIDS ARE REALLY KEEPING UP!";
					size = SMALL;
				case 9:
					text = "NU-HA!! I NEVER HAD SUCH FUN, FUN!!";
					size = MEDIUM;
				default:
					var pool = [
						"CHAOS, CHAOS!",
						"I CAN DO ANYTHING!",
						"BYE BYE!"
					];
					var rand = FlxG.random.int(0, pool.length - 1);
					text = pool[rand];
					switch (rand)
					{
						case 0:
							size = TINY;
							playVoice(SOUND_CHAOS);
						case 1:
							size = SMALL;
							playVoice(SOUND_ANYTHING);
						case 2:
							size = TINY;
					}
			}
		}

		state.showBossBubble(size, text);
	}

	private function playVoice(path:String):Void
	{
		if (Assets.exists(path))
		{
			FlxG.sound.play(path);
		}
	}
}
