package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import flixel.FlxG;
import states.BattleState;
import ui.SpeechBubble.BubbleSize;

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
			text = "But I've Been: Secretly Downloading My Ultimate Move The Whole Time";
			size = SMALL;
		}
		else
		{
			switch (state.roundCount)
			{
				case 1:
					text = "You Are Just In Time To Witness My World Domination";
					size = MEDIUM;
				case 2:
					text = "Not Bad You Foolish Children";
					size = SMALL;
				case 3:
					text = "But No Matter How Long This Battle Drags On";
					size = MEDIUM;
				case 4:
					text = "I Can Simply Make Another Barrier Using My: Drink";
					size = MEDIUM;
				case 5:
					text = "Bottoms Up";
					size = TINY;
				case 6:
					text = "Wait A Second";
					size = SMALL;
				case 7:
					text = "Hey Chat Does Anyone Know What Happened To That Stuff";
					size = MEDIUM;
				case 8:
					text = "What The";
					size = TINY;
				case 9:
					text = "What Are You Doing";
					size = MEDIUM;
				default:
					var pool = [
                        "(Regal Laughter)",
                        "Perish Under My Bosom Or Whatever",
                        "I'm Computer"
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