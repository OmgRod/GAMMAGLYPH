package battle;

import battle.FightData;
import battle.bosses.JevilFight;
import battle.bosses.KingFight;
import battle.bosses.KnightFight;
import battle.bosses.QueenFight;
import battle.bosses.SpamtonFight;
import battle.bosses.TennaFight;
import flixel.FlxG;

class FightRegistry
{
	public static function getController(bossId:String):FightController
	{
		return switch (bossId.toLowerCase())
		{
			case "king": new KingFight();
			case "jevil": new JevilFight();
			case "queen": new QueenFight();
			case "spamton": new SpamtonFight();
			case "tenna": new TennaFight();
			case "knight": new KnightFight();
			default: new KingFight();
		}
	}

	public static function pickNextAttack(config:BossConfig, turnNumber:Int):String
	{
		if (turnNumber == 1 && config.initialAttack != null)
			return config.initialAttack;

		var totalWeight:Float = 0;
		for (atk in config.attacks)
			totalWeight += atk.weight;

		var roll:Float = FlxG.random.float(0, totalWeight);
		var cumulative:Float = 0;

		for (atk in config.attacks)
		{
			cumulative += atk.weight;
			if (roll <= cumulative)
				return atk.id;
		}

		return config.attacks[0].id;
	}
}
