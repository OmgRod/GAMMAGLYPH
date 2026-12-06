package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import flixel.FlxG;
import states.BattleState;
import ui.SpeechBubble.BubbleSize;
import utils.TranslationService;

class KingFight extends BaseFight
{
	public function new()
	{
		super();
	}

	override public function getConfig():BossConfig
	{
		return {
			id: "king",
			name: "King",
			maxHealth: 2800,
			defaultPlayerHealth: 90,
			musicPath: "assets/sounds/battle/king.ogg",
			spriteScale: 1.2,
			initialAttack: "diamond-vertical",
			extremeAttack: "impossible",
			soulMode: "red",
			attacks: [
				{ id: "diamond-vertical",  weight: 60 },
				{ id: "spades-horizontal", weight: 50 },
				{ id: "spades-wavy",       weight: 70 }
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
			text = TranslationService.get("boss.king.impossible");
			size = MEDIUM;
		}
		else
		{
			switch (state.roundCount)
			{
				case 1:
					text = TranslationService.get("boss.king.round1");
					size = MEDIUM;
				case 2:
					text = TranslationService.get("boss.king.round2");
					size = SMALL;
				case 3:
					text = TranslationService.get("boss.king.round3");
					size = LARGE;
				case 4:
					text = TranslationService.get("boss.king.round4");
					size = MEDIUM;
				case 5:
					text = TranslationService.get("boss.king.round5");
					size = MEDIUM;
				case 6:
					text = TranslationService.get("boss.king.round6");
					size = SMALL;
				case 7:
					text = TranslationService.get("boss.king.round7");
					size = MEDIUM;
				case 8:
					text = TranslationService.get("boss.king.round8");
					size = SMALL;
				case 9:
					text = TranslationService.get("boss.king.round9");
					size = SMALL;
				default:
					var pool = [
						TranslationService.get("boss.king.default1"),
						TranslationService.get("boss.king.default2")
					];
					text = pool[FlxG.random.int(0, pool.length - 1)];
					size = TINY;
			}
		}

		state.showBossBubble(size, text);
	}
}
