package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import flixel.FlxG;
import openfl.utils.Assets;
import states.BattleState;
import ui.SpeechBubble.BubbleSize;
import utils.TranslationService;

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
			text = TranslationService.get("boss.jevil.impossible");
			size = SMALL;
		}
		else
		{
			switch (state.roundCount)
			{
				case 1:
					playVoice(SOUND_CHAOS);
					text = TranslationService.get("boss.jevil.round1");
					size = MEDIUM;
				case 2:
					text = TranslationService.get("boss.jevil.round2");
					size = SMALL;
				case 3:
					text = TranslationService.get("boss.jevil.round3");
					size = MEDIUM;
				case 4:
					text = TranslationService.get("boss.jevil.round4");
					size = MEDIUM;
				case 5:
					text = TranslationService.get("boss.jevil.round5");
					size = MEDIUM;
				case 6:
					playVoice(SOUND_ANYTHING);
					text = TranslationService.get("boss.jevil.round6");
					size = SMALL;
				case 7:
					text = TranslationService.get("boss.jevil.round7");
					size = MEDIUM;
				case 8:
					text = TranslationService.get("boss.jevil.round8");
					size = SMALL;
				case 9:
					text = TranslationService.get("boss.jevil.round9");
					size = MEDIUM;
				default:
					var pool = [
						TranslationService.get("boss.jevil.default1"),
						TranslationService.get("boss.jevil.default2"),
						TranslationService.get("boss.jevil.default3")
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
