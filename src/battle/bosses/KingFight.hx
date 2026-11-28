package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import flixel.FlxG;
import states.BattleState;
import ui.SpeechBubble.BubbleSize;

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
			text = "NO MORE ROUNDS. NO MORE TURNS. PERISH!";
			size = MEDIUM;
		}
		else
		{
			switch (state.roundCount)
			{
				case 1:
					text = "Behold my true, un-placeholder form!";
					size = MEDIUM;
				case 2:
					text = "Do you still find me amusing, Lightners?!";
					size = SMALL;
				case 3:
					text = "No more technical difficulties. Only destruction!";
					size = LARGE;
				case 4:
					text = "I will crush you into literal pixels!";
					size = MEDIUM;
				case 5:
					text = "Quiet! Your dialogue cannot save you now!";
					size = MEDIUM;
				case 6:
					text = "Why do you refuse to kneel?!";
					size = SMALL;
				case 7:
					text = "I am the King of this world! You are NOTHING!";
					size = MEDIUM;
				case 8:
					text = "Enough of this stalling! FALL!";
					size = SMALL;
				case 9:
					text = "I will tear your SOUL to pieces!";
					size = SMALL;
				default:
					var pool = ["PERISH!", "Bow before the King!"];
					text = pool[FlxG.random.int(0, pool.length - 1)];
					size = TINY;
			}
		}

		state.showBossBubble(size, text);
	}
}
