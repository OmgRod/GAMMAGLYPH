package battle;

import battle.FightController;
import battle.FightData;
import states.BattleState;

class BaseFight implements FightController
{
	public function new() {}

	public function getConfig():BossConfig
	{
		throw "getConfig must be implemented by subclass";
	}

	public function onBattleStart(state:BattleState):Void
	{
		var cfg = getConfig();
		if (state.bossSprite != null)
		{
			state.bossSprite.setSpriteScale(cfg.spriteScale);
		}
	}

	public function onAttackStart(state:BattleState, attackId:String):Void {}

	public function pickNextAttack(state:BattleState):Null<String>
	{
		return null;
	}

	public function onUpdate(state:BattleState, elapsed:Float):Void {}

	public function onBossHurt(state:BattleState, damage:Int):Void {}

	public function onTurnEnd(state:BattleState):Void {}

	public function onBattleEnd(state:BattleState, victory:Bool):Void {}
}
