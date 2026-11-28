package battle;

import flixel.FlxBasic;
import flixel.FlxG;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.util.FlxTimer;
import openfl.utils.Assets;
import states.BattleState;

class AttackManager extends FlxBasic
{
	public var bullets:FlxTypedGroup<BattleBullet>;
	private var state:BattleState;
	private var activeTimers:Array<FlxTimer> = [];

	private var isAttackRunning:Bool = false;
	private var spawningFinished:Bool = false;
	private var waitAfterSpawnTimer:Float = 0;
	private var maxDrainWait:Float = 4.0;
	private var currentOnComplete:Void->Void;

	public function new(state:BattleState)
	{
		super();
		this.state = state;
		bullets = new FlxTypedGroup<BattleBullet>();
		state.add(this);
		state.add(bullets);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!isAttackRunning || !spawningFinished)
			return;

		waitAfterSpawnTimer += elapsed;

		if (bullets.countLiving() == 0 || waitAfterSpawnTimer >= maxDrainWait)
		{
			finishCurrentAttack();
		}
	}

	private function finishCurrentAttack():Void
	{
		if (!isAttackRunning)
			return;

		var callback = currentOnComplete;
		clearAll();

		if (callback != null)
		{
			callback();
		}
	}

	public function startAttack(attackId:String, onComplete:Void->Void):Void
	{
		clearAll();

		isAttackRunning = true;
		spawningFinished = false;
		waitAfterSpawnTimer = 0;
		maxDrainWait = 4.5;
		currentOnComplete = onComplete;

		switch (attackId)
		{
			case "diamond-vertical":
				runDiamondVertical(10.0, true);

			case "impossible":
				runDiamondVertical(15.0, false);

			case "spades-horizontal":
				maxDrainWait = 6.0;
				runFourLaneSpades("spades-horizontal");

			case "spades-wavy":
				maxDrainWait = 6.0;
				runFourLaneSpades("spades-wavy");

			case "chaos-ring":
				maxDrainWait = 6.0;
				runChaosRing();

			case "scythe":
				maxDrainWait = 4.0;
				runScythe();

			case "diamond-target":
				maxDrainWait = 4.0;
				runDiamondTarget();

			case "random-buttons":
				maxDrainWait = 4.0;
				runRandomButtons();

			case "queen-head":
				maxDrainWait = 6.0;
				runQueenHead();

			case "stomp":
				maxDrainWait = 5.0;
				runStomp();

			case "acid":
				maxDrainWait = 5.0;
				runAcid();

			default:
				runDiamondVertical(10.0, true);
		}
	}

	private function runDiamondVertical(duration:Float, useRandomDelay:Bool):Void
	{
		var elapsedAttack:Float = 0;

		function scheduleNext():Void
		{
			if (!isAttackRunning)
				return;

			if (elapsedAttack >= duration)
			{
				spawningFinished = true;
				return;
			}

			spawnBullet("diamond-vertical");

			var waitSec:Float = useRandomDelay ? FlxG.random.float(0.01, 0.15) : (1.0 / 30.0);
			elapsedAttack += waitSec;

			var t = new FlxTimer().start(waitSec, function(_)
			{
				scheduleNext();
			});
			activeTimers.push(t);
		}

		scheduleNext();
	}

	private function runFourLaneSpades(prefix:String):Void
	{
		var lanes = [
			'${prefix}//left1',
			'${prefix}//right1',
			'${prefix}//left2',
			'${prefix}//right2'
		];

		for (lane in lanes)
		{
			spawnBullet(lane);
			var t = new FlxTimer().start(1.0, function(_)
			{
				if (isAttackRunning)
					spawnBullet(lane);
			}, 9);
			activeTimers.push(t);
		}

		var spawnDoneTimer = new FlxTimer().start(10.0, function(_)
		{
			spawningFinished = true;
		});
		activeTimers.push(spawnDoneTimer);
	}

	private function runRandomButtons():Void
	{
		var spawned:Int = 0;
		var t = new FlxTimer().start(0.5, function(_)
		{
			if (!isAttackRunning)
				return;

			spawnBullet("random-button");
			spawned++;

			if (spawned >= 5)
			{
				spawningFinished = true;
			}
		}, 5);
		activeTimers.push(t);
	}

	private function runChaosRing():Void
	{
		var ringIndex:Int = 0;

		function spawnRing():Void
		{
			if (!isAttackRunning)
				return;

			if (ringIndex >= 3)
			{
				spawningFinished = true;
				return;
			}

			var spadeIndex:Int = 0;
			var localAngle:Float = 0;

			function spawnSpade():Void
			{
				if (!isAttackRunning)
					return;

				localAngle += 360.0 / 16.0;
				spawnBullet("chaos-ring", localAngle);
				spadeIndex++;

				if (spadeIndex < 16)
				{
					var t = new FlxTimer().start(0.15, function(_)
					{
						spawnSpade();
					});
					activeTimers.push(t);
				}
				else
				{
					ringIndex++;
					var t = new FlxTimer().start(1.15, function(_)
					{
						spawnRing();
					});
					activeTimers.push(t);
				}
			}

			spawnSpade();
		}

		spawnRing();
	}

	private function runScythe():Void
	{
		var elapsedAttack:Float = 0;

		function scheduleNext():Void
		{
			if (!isAttackRunning)
				return;

			if (elapsedAttack >= 10.0)
			{
				var t = new FlxTimer().start(1.0, function(_)
				{
					spawningFinished = true;
				});
				activeTimers.push(t);
				return;
			}

			spawnBullet("scythe");
			elapsedAttack += 0.3;

			var t = new FlxTimer().start(0.3, function(_)
			{
				scheduleNext();
			});
			activeTimers.push(t);
		}

		scheduleNext();
	}

	private function runDiamondTarget():Void
	{
		var elapsedAttack:Float = 0;

		function scheduleNextBurst():Void
		{
			if (!isAttackRunning)
				return;

			if (elapsedAttack >= 10.0)
			{
				var t = new FlxTimer().start(1.0, function(_)
				{
					spawningFinished = true;
				});
				activeTimers.push(t);
				return;
			}

			var localAngle:Float = FlxG.random.float(1, 360);
			if (Assets.exists("assets/sounds/attacks/jevilOh.wav"))
			{
				FlxG.sound.play("assets/sounds/attacks/jevilOh.wav");
			}

			var cloneCount:Int = 0;
			function spawnOne():Void
			{
				if (!isAttackRunning)
					return;

				spawnBullet("diamond-target", localAngle);
				cloneCount++;

				if (cloneCount < 3)
				{
					var t = new FlxTimer().start(0.05, function(_)
					{
						spawnOne();
					});
					activeTimers.push(t);
				}
				else
				{
					elapsedAttack += (3 * 0.05) + 0.2;
					var t = new FlxTimer().start(0.05 + 0.2, function(_)
					{
						scheduleNextBurst();
					});
					activeTimers.push(t);
				}
			}

			spawnOne();
		}

		scheduleNextBurst();
	}

	private function runQueenHead():Void
	{
		var outerStep:Int = 0;

		function runOuterLoop():Void
		{
			if (!isAttackRunning)
				return;

			if (outerStep >= 4)
			{
				spawningFinished = true;
				return;
			}

			var innerStep:Int = 0;

			function runInnerLoop():Void
			{
				if (!isAttackRunning)
					return;

				spawnBullet("queen-head");
				innerStep++;

				if (innerStep < 4)
				{
					var t = new FlxTimer().start(0.2, function(_)
					{
						runInnerLoop();
					});
					activeTimers.push(t);
				}
				else
				{
					outerStep++;
					var waitOuter = new FlxTimer().start(5.0, function(_)
					{
						runOuterLoop();
					});
					activeTimers.push(waitOuter);
				}
			}

			runInnerLoop();
		}

		runOuterLoop();
	}

	private function runStomp():Void
	{
		var singleCount:Int = 0;

		function runSingleBoots():Void
		{
			if (!isAttackRunning)
				return;

			if (singleCount < 7)
			{
				spawnBullet("boot");
				singleCount++;
				var t = new FlxTimer().start(2.0, function(_)
				{
					runSingleBoots();
				});
				activeTimers.push(t);
			}
			else
			{
				runDoubleBoots(0);
			}
		}

		runSingleBoots();
	}

	private function runDoubleBoots(pairCount:Int):Void
	{
		if (!isAttackRunning)
			return;

		if (pairCount >= 3)
		{
			spawningFinished = true;
			return;
		}

		spawnBullet("boot");
		spawnBullet("boot");

		var t = new FlxTimer().start(2.0, function(_)
		{
			runDoubleBoots(pairCount + 1);
		});
		activeTimers.push(t);
	}

	private function runAcid():Void
	{
		var elapsedAttack:Float = 0;
		var stepInterval:Float = 0.6;
		var maxDuration:Float = 10.0;

		function runCycle():Void
		{
			if (!isAttackRunning)
				return;

			if (elapsedAttack >= maxDuration)
			{
				var doneTimer = new FlxTimer().start(1.0, function(_)
				{
					spawningFinished = true;
				});
				activeTimers.push(doneTimer);
				return;
			}

			var burstIdx:Int = 0;
			function spawnThree():Void
			{
				if (!isAttackRunning)
					return;

				spawnBullet("acid");
				burstIdx++;

				if (burstIdx < 3)
				{
					var t = new FlxTimer().start(0.2, function(_)
					{
						spawnThree();
					});
					activeTimers.push(t);
				}
				else
				{
					elapsedAttack += stepInterval;
					var afterBurst = new FlxTimer().start(0.2, function(_)
					{
						runCycle();
					});
					activeTimers.push(afterBurst);
				}
			}

			spawnThree();
		}

		runCycle();
	}

	public function spawnBullet(type:String, ?angleParam:Float = 0, ?spawnX:Float, ?spawnY:Float):Void
	{
		var bullet = new BattleBullet(state, type, angleParam, this);
		if (spawnX != null && spawnY != null)
		{
			bullet.setSpawnPosition(spawnX, spawnY);
		}
		bullets.add(bullet);
	}

	public function clearAll():Void
	{
		isAttackRunning = false;
		spawningFinished = false;
		waitAfterSpawnTimer = 0;
		currentOnComplete = null;

		for (t in activeTimers)
		{
			if (t != null) t.cancel();
		}
		activeTimers = [];

		if (bullets != null)
		{
			bullets.forEachAlive(function(b:BattleBullet)
			{
				b.kill();
			});
		}
	}
}