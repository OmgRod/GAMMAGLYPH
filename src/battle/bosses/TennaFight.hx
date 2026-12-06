package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import flixel.FlxG;
import states.BattleState;
import ui.SpeechBubble.BubbleSize;
import utils.TranslationService;

class TennaFight extends BaseFight
{
	public function new()
	{
		super();
	}

	override public function getConfig():BossConfig
	{
		return {
			id: "tenna",
			name: "Tenna",
			maxHealth: 5500,
			defaultPlayerHealth: 160,
			musicPath: "assets/sounds/battle/tenna.ogg",
			spriteScale: 1.2,
			initialAttack: "stars",
			extremeAttack: "impossible",
			soulMode: "red",
			attacks: [
				{ id: "stars",             weight: 80 },
				{ id: "smash-cut",         weight: 60 },
				{ id: "lanino-elnina",     weight: 70 }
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
			text = TranslationService.get("boss.tenna.impossible");
			size = MEDIUM;
		}
		else
		{
			switch (state.roundCount)
			{
				case 1:
					text = TranslationService.get("boss.tenna.round1");
					size = LARGE;
				case 2:
					text = TranslationService.get("boss.tenna.round2");
					size = MEDIUM;
				case 3:
					text = TranslationService.get("boss.tenna.round3");
					size = MEDIUM;
				case 4:
					text = TranslationService.get("boss.tenna.round4");
					size = MEDIUM;
				case 5:
					text = TranslationService.get("boss.tenna.round5");
					size = MEDIUM;
				case 6:
					text = TranslationService.get("boss.tenna.round6");
					size = MEDIUM;
				case 7:
					text = TranslationService.get("boss.tenna.round7");
					size = MEDIUM;
				case 8:
					text = TranslationService.get("boss.tenna.round8");
					size = MEDIUM;
				case 9:
					text = TranslationService.get("boss.tenna.round9");
					size = LARGE;
				default:
					var pool = [
						TranslationService.get("boss.tenna.default1"),
						TranslationService.get("boss.tenna.default2"),
						TranslationService.get("boss.tenna.default3")
					];
					text = pool[FlxG.random.int(0, pool.length - 1)];
					size = SMALL;
			}
		}

		state.showBossBubble(size, text);
	}
}
