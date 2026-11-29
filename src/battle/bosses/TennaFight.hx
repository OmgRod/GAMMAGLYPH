package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import flixel.FlxG;
import states.BattleState;
import ui.SpeechBubble.BubbleSize;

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
					text = "1000 POINTS, JUST 1000 POINTS AND I'LL GIVE IT UP! BUT DON'T THINK IT'S GONNA BE EASY!! BECAUSE TODAY... WE'VE GOT AN ALL-STAR CAST!";
					size = LARGE;
				case 2:
					text = "Haha, no way we can use that take! CUT!! CUT, I said! CUT! ... SMASH CUT!";
					size = MEDIUM;
				case 3:
					text = "You guys are so good, it's making me LAUGH! How about we play you a RIMSHOT!?";
					size = MEDIUM;
				case 4:
					text = "Sick of the CLASSICS!? We'll make 'em NEO! NEO shows, NEO programs, just watch, watch, WATCH!";
					size = MEDIUM;
				case 5:
					text = "Who SAYS an old CRT can't learn new tricks!? LOOK!! The 6PM show!? I'll show it at 5!!";
					size = MEDIUM;
				case 6:
					text = "Ratings!? HA! I'll show you CHARISMA! HD's nothing when you got NOSTALGIA!";
					size = MEDIUM;
				case 7:
					text = "Susie, you liked watching, didn't you!?! Come, on! Tell 'em! Tell 'em!";
					size = MEDIUM;
				case 8:
					text = "I'm still MARVELOUS! I'm still MYSTERIOUS! Toriel oughta know she doesn't NEED a new TV!!";
					size = MEDIUM;
				case 9:
					text = "That's it! It's time for the FINAL EPISODE! What will happen to our HEROES... When they REALIZE this show is NEVER gonna end!?";
					size = LARGE;
				default:
					var pool = ["WE'VE GOT AN ALL-STAR CAST!", "HOW BOUT A LITTLE SLICE OF LIFE!?", "IT'S! TV! TIME!"];
					text = pool[FlxG.random.int(0, pool.length - 1)];
					size = SMALL;
			}
		}

		state.showBossBubble(size, text);
	}
}
