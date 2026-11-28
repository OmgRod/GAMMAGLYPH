package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import flixel.FlxG;
import states.BattleState;
import ui.SpeechBubble.BubbleSize;
import utils.GameData;

class SpamtonFight extends BaseFight
{
	private var powerOfNeoTriggered:Bool = false;
	private var heartAttackPhase2Triggered:Bool = false;
	private var spamMailCount:Int = 0;
	private var lastAttackId:String = "";

	public function new()
	{
		super();
	}

	override public function getConfig():BossConfig
	{
		return {
			id: "spamton",
			name: "Spamton NEO",
			maxHealth: 4809,
			defaultPlayerHealth: 90,
			musicPath: "assets/sounds/battle/spamton.ogg",
			spriteScale: 1.5,
			initialAttack: "flying-heads",
			extremeAttack: "impossible",
			soulMode: "yellow",
			attacks: [
				{ id: "flying-heads",  weight: 60 },
				{ id: "spam-mail",     weight: 50 },
				{ id: "heart-attack",  weight: 45 },
				{ id: "call-for-you",  weight: 65 },
				{ id: "spamtons-face", weight: 45 },
				{ id: "power-of-neo",  weight: 10 }
			]
		};
	}

	override public function pickNextAttack(state:BattleState):Null<String>
	{
		var hpRatio:Float = (GameData.originalBossHealth > 0)
			? (GameData.enemyHealth / GameData.originalBossHealth)
			: 1.0;

		if (!powerOfNeoTriggered && hpRatio <= 0.10)
		{
			powerOfNeoTriggered = true;
			lastAttackId = "power-of-neo";
			return "power-of-neo";
		}

		if (!heartAttackPhase2Triggered && hpRatio < 0.30)
		{
			heartAttackPhase2Triggered = true;
			lastAttackId = "heart-attack";
			return "heart-attack";
		}

		if (lastAttackId == "spam-mail" && spamMailCount >= 2 && hpRatio > 0.30)
		{
			lastAttackId = "flying-heads";
			return "flying-heads";
		}

		return null;
	}

	override public function onAttackStart(state:BattleState, attackId:String):Void
	{
		lastAttackId = attackId;
		if (attackId == "spam-mail")
			spamMailCount++;

		if (state.bossSprite != null)
		{
			state.bossSprite.setSpriteScale(attackId == "power-of-neo" ? 2.4 : getConfig().spriteScale);
		}

		if (attackId == "random-buttons")
			return;

		var text:String = "";
		var size:BubbleSize = MEDIUM;

		if (attackId == "impossible")
		{
			text = "IT'S TIME TO MAKE A VERY [Special] DEAL!!";
			size = MEDIUM;
		}
		else
		{
			switch (state.roundCount)
			{
				case 1:
					text = "DON'T YOU WANNA BE A [BIG SHOT]?!";
					size = MEDIUM;
				case 2:
					text = "CAN A [Little Sponge] DO THIS?";
					size = SMALL;
				case 3:
					text = "CAN'T YOU SEE?! THIS BODY IS [200% Pure Freedom]!";
					size = LARGE;
				case 4:
					text = "GIVE ME YOUR [HeartShapedObject]!!";
					size = MEDIUM;
				case 5:
					text = "STOP SHOOTING!! YOU'RE RUINING THE [Merchandise]!";
					size = MEDIUM;
				case 6:
					text = "MY [Strings]!! WHO'S PULLING MY [Strings]?!";
					size = SMALL;
				case 7:
					text = "I'M NOT A [Puppet] ANYMORE! I'M A [Real Boy]!";
					size = MEDIUM;
				case 8:
					text = "[Hyperlink Blocked.]";
					size = SMALL;
				case 9:
					text = "IT BURNS!! OW! STOP! HELP ME! IT BURNS!!";
					size = SMALL;
				default:
					var pool = ["[[BIG SHOT]]!!", "BUY! BUY! BUY!"];
					text = pool[FlxG.random.int(0, pool.length - 1)];
					size = TINY;
			}
		}

		state.showBossBubble(size, text);
	}

	override public function onTurnEnd(state:BattleState):Void
	{
		if (state.bossSprite != null)
		{
			state.bossSprite.setSpriteScale(getConfig().spriteScale);
		}
	}
}