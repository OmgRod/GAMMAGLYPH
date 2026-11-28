package battle;

import battle.FightData;
import states.BattleState;

interface FightController
{
	public function getConfig():BossConfig;
	public function onBattleStart(state:BattleState):Void;
	public function onUpdate(state:BattleState, elapsed:Float):Void;
	public function onBossHurt(state:BattleState, damage:Int):Void;
	public function onAttackStart(state:BattleState, attackId:String):Void;
	public function pickNextAttack(state:BattleState):Null<String>;
	public function onTurnEnd(state:BattleState):Void;
	public function onBattleEnd(state:BattleState, won:Bool):Void;
}