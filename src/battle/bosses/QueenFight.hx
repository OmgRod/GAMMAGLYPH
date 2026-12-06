package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import flixel.FlxG;
import states.BattleState;
import ui.SpeechBubble.BubbleSize;
import utils.TranslationService;

class QueenFight extends BaseFight
{
	public function new()
	{
		super();
	}

	override public function getConfig():BossConfig
	{
		return {
			id: "queen",
			name: "Queen",
			maxHealth: 1510,
			defaultPlayerHealth: 90,
			musicPath: "assets/sounds/battle/queen.ogg",
			spriteScale: 1.2,
			initialAttack: "queen-head",
			extremeAttack: "impossible",
			soulMode: "red",
			attacks: [
				{ id: "queen-head", weight: 50 },
				{ id: "stomp", weight: 40 },
				{ id: "acid", weight: 45 }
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
			text = TranslationService.get("boss.queen.impossible");
			size = SMALL;
		}
		else
		{
			switch (state.roundCount)
			{
				case 1:
					text = TranslationService.get("boss.queen.round1");
					size = MEDIUM;
				case 2:
					text = TranslationService.get("boss.queen.round2");
					size = SMALL;
				case 3:
					text = TranslationService.get("boss.queen.round3");
					size = MEDIUM;
				case 4:
					text = TranslationService.get("boss.queen.round4");
					size = MEDIUM;
				case 5:
					text = TranslationService.get("boss.queen.round5");
					size = TINY;
				case 6:
					text = TranslationService.get("boss.queen.round6");
					size = SMALL;
				case 7:
					text = TranslationService.get("boss.queen.round7");
					size = MEDIUM;
				case 8:
					text = TranslationService.get("boss.queen.round8");
					size = TINY;
				case 9:
					text = TranslationService.get("boss.queen.round9");
					size = MEDIUM;
				default:
					var pool = [
                        TranslationService.get("boss.queen.default1"),
                        TranslationService.get("boss.queen.default2"),
                        TranslationService.get("boss.queen.default3")
                    ];
                    var rand = FlxG.random.int(0, pool.length - 1);
					text = pool[rand];
					size = SMALL;
                    if (rand == 2) size = TINY;
			}
		}

		state.showBossBubble(size, text);
	}
}