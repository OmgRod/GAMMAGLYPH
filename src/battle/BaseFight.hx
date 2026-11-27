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
		if (state.bossSprite != null && cfg.spriteScale != 1.0)
		{
			var bottomY = state.bossSprite.y + state.bossSprite.height;
			var centerX = state.bossSprite.x + (state.bossSprite.width * 0.5);

			state.bossSprite.scale.set(cfg.spriteScale, cfg.spriteScale);
			state.bossSprite.updateHitbox();

			state.bossSprite.x = centerX - (state.bossSprite.width * 0.5);
			state.bossSprite.y = bottomY - state.bossSprite.height;
		}
	}

	public function onAttackStart(state:BattleState, attackId:String):Void {}

	public function onUpdate(state:BattleState, elapsed:Float):Void {}

	public function onBossHurt(state:BattleState, damage:Int):Void {}

	public function onTurnEnd(state:BattleState):Void {}

	public function onBattleEnd(state:BattleState, victory:Bool):Void {}
}
