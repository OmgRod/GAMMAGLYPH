package battle.bosses;

import battle.BaseFight;
import battle.FightData;
import states.BattleState;

class KnightFight extends BaseFight
{
	public function new()
	{
		super();
	}

	override public function getConfig():BossConfig
	{
		return {
			id: "knight",
			name: "The Roaring Knight",
			maxHealth: 7300,
			defaultPlayerHealth: 160,
			musicPath: "assets/sounds/battle/knight.ogg",
			spriteScale: 1.0,
			initialAttack: "knight-stars",
			extremeAttack: "impossible",
			soulMode: "red",
			attacks: [
				{ id: "knight-stars",     weight: 60 },
				{ id: "tracking-swords",  weight: 60 },
				{ id: "box-splitter",     weight: 60 },
				{ id: "sword-tunnel",     weight: 60 },
				{ id: "rotating-slash",   weight: 60 }
			]
		};
	}

	override public function onAttackStart(state:BattleState, attackId:String):Void
	{
	}
}
