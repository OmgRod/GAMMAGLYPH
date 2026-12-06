package battle;

import flixel.FlxBasic;
import flixel.FlxG;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.util.FlxTimer;
import openfl.filters.ShaderFilter;
import openfl.utils.Assets;
import shaders.SmashCutShader;
import states.BattleState;
import utils.GameData;

class AttackManager extends FlxBasic
{
	public var bullets:FlxTypedGroup<BattleBullet>;
	private var state:BattleState;
	private var activeTimers:Array<FlxTimer> = [];

	private var isAttackRunning:Bool = false;
	public var spawningFinished:Bool = false;
	private var waitAfterSpawnTimer:Float = 0;
	private var maxDrainWait:Float = 4.0;
	private var currentOnComplete:Void->Void;

	private var flyingHeadsUses:Int = 0;
	private var spamMailUses:Int = 0;
	private var heartAttackUses:Int = 0;
	private var callForYouUses:Int = 0;
	private var spamtonsFaceUses:Int = 0;
	private var powerOfNEOUses:Int = 0;

	public var facePartHP:Array<Int> = [16, 16, 16];
	public var facePartDead:Array<Bool> = [false, false, false];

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

			case "stars":
				maxDrainWait = 1.5;
				runStars(10.0);

			case "smash-cut":
				maxDrainWait = 1.5;
				runSmashCut(10.0);

			case "lanino-elnina":
				maxDrainWait = 0.5;
				runLaninoElnina(10.0);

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

			case "flying-heads":
				maxDrainWait = 6.0;
				flyingHeadsUses++;
				runFlyingHeads(flyingHeadsUses);

			case "spam-mail":
				maxDrainWait = 6.0;
				spamMailUses++;
				runSpamMail(spamMailUses);

			case "heart-attack":
				maxDrainWait = 18.0;
				heartAttackUses++;
				runHeartAttack(heartAttackUses);

			case "call-for-you":
				maxDrainWait = 6.0;
				callForYouUses++;
				runCallForYou(callForYouUses);

			case "spamtons-face":
				maxDrainWait = 6.0;
				spamtonsFaceUses++;
				runSpamtonsFace(spamtonsFaceUses);

			case "power-of-neo":
				maxDrainWait = 12.0;
				powerOfNEOUses++;
				runPowerOfNEO(powerOfNEOUses);

			case "knight-stars", "tracking-swords", "box-splitter", "sword-tunnel", "rotating-slash":
				maxDrainWait = 0;
				spawningFinished = true;

			default:
				runDiamondVertical(10.0, true);
		}
	}

	private function timer(delay:Float, cb:FlxTimer->Void, ?loops:Int = 1):FlxTimer
	{
		var t = new FlxTimer().start(delay, cb, loops);
		activeTimers.push(t);
		return t;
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

			timer(waitSec, function(_) { scheduleNext(); });
		}

		scheduleNext();
	}

	private function runStars(duration:Float):Void
	{
		var elapsedAttack:Float = 0.0;

		function spawnBurst(remaining:Int):Void
		{
			if (!isAttackRunning)
				return;

			if (elapsedAttack >= duration)
			{
				spawningFinished = true;
				return;
			}

			if (remaining > 0)
			{
				spawnBullet("star");
				elapsedAttack += 0.2;
				timer(0.2, function(_) { spawnBurst(remaining - 1); });
			}
			else
			{
				elapsedAttack += 0.2;
				timer(0.2, function(_) { spawnBurst(3); });
			}
		}

		spawnBurst(3);
	}

	private var smashCutShader:SmashCutShader;
	private var smashCutFilter:ShaderFilter;

	private function clearSmashCutShader():Void
	{
		if (smashCutFilter != null && FlxG.camera != null && FlxG.camera.filters != null)
		{
			FlxG.camera.filters.remove(smashCutFilter);
		}
		if (state != null)
		{
			state.smashCutShiftPx = 0;
		}
		smashCutFilter = null;
		smashCutShader = null;
	}

	private function runSmashCut(duration:Float):Void
	{
		clearSmashCutShader();

		smashCutShader = new SmashCutShader();
		smashCutFilter = new ShaderFilter(smashCutShader);

		if (FlxG.camera.filters == null)
			FlxG.camera.filters = [];
		FlxG.camera.filters.push(smashCutFilter);

		var box = state.boxBounds;
		var marginX:Float = 32.0;
		var minX:Float = Math.max(0.0, (box.x - marginX) / FlxG.width);
		var maxX:Float = Math.min(1.0, (box.x + box.width + marginX) / FlxG.width);
		var minY:Float = Math.max(0.0, (box.y - 8.0) / FlxG.height);
		var maxY:Float = Math.min(1.0, (box.y + box.height + 8.0) / FlxG.height);
		var splitY:Float = (box.y + box.height * 0.5) / FlxG.height;

		smashCutShader.uBoxMin.value = [minX, minY];
		smashCutShader.uBoxMax.value = [maxX, maxY];
		smashCutShader.uSplitY.value = [splitY];
		state.smashCutSplitY = box.y + box.height * 0.5;

		var elapsedAttack:Float = 0.0;
		var step:Float = 1.0 / 60.0;
		var maxShiftPx:Float = 20.0;
		var lightningDone:Bool = false;

		function runLightningCycle(cyclesLeft:Int):Void
		{
			if (!isAttackRunning)
				return;

			if (cyclesLeft <= 0)
			{
				lightningDone = true;
				return;
			}

			var sweepLeft:Float->Void = null;

			function sweepRight(lx:Float):Void
			{
				if (!isAttackRunning)
					return;
				if (lx > 50)
				{
					timer(0.45, function(_) { sweepLeft(132); });
					return;
				}
				spawnBullet("lightning", lx);
				timer(0.08, function(_) { sweepRight(lx + 24); });
			}

			sweepLeft = function(lx:Float):Void
			{
				if (!isAttackRunning)
					return;
				if (lx < -50)
				{
					timer(0.6, function(_) { runLightningCycle(cyclesLeft - 1); });
					return;
				}
				spawnBullet("lightning", lx);
				timer(0.08, function(_) { sweepLeft(lx - 24); });
			}

			sweepRight(-132);
		}

		runLightningCycle(3);

		function tick():Void
		{
			if (!isAttackRunning || smashCutShader == null)
			{
				clearSmashCutShader();
				return;
			}

			elapsedAttack += step;
			if (lightningDone)
			{
				clearSmashCutShader();
				spawningFinished = true;
				return;
			}

			var shiftPx:Float = Math.sin(elapsedAttack * 2.5) * maxShiftPx;
			state.smashCutShiftPx = shiftPx;
			smashCutShader.uShift.value = [shiftPx / FlxG.width];
			timer(step, function(_) { tick(); });
		}

		tick();
	}

	private var umbrellaSprite:flixel.FlxSprite;
	private var laninoBalls:Array<{sprite:flixel.FlxSprite, vx:Float, vy:Float, prefix:String, animTimer:Float, frame:Int}> = [];

	private function clearLaninoElnina():Void
	{
		if (umbrellaSprite != null)
		{
			state.remove(umbrellaSprite, true);
			umbrellaSprite.destroy();
			umbrellaSprite = null;
		}
		for (b in laninoBalls)
		{
			if (b.sprite != null)
			{
				state.remove(b.sprite, true);
				b.sprite.destroy();
			}
		}
		laninoBalls = [];
		if (state != null)
		{
			state.tweenBoxScale(1.0, 1.0, 0.25);
		}
	}

	private function runLaninoElnina(duration:Float):Void
	{
		clearLaninoElnina();
		state.tweenBoxScale(0.55, 0.75, 0.25);

		umbrellaSprite = new flixel.FlxSprite();
		if (Assets.exists("assets/costumes/attacks/umbrella.png"))
		{
			umbrellaSprite.loadGraphic("assets/costumes/attacks/umbrella.png");
		}
		else
		{
			umbrellaSprite.makeGraphic(40, 14, flixel.util.FlxColor.WHITE);
		}
		state.add(umbrellaSprite);

		var box = state.boxBounds;
		function spawnBall(p:String, xFrac:Float, initialVx:Float):Void
		{
			var s = new flixel.FlxSprite();
			var firstPath = 'assets/costumes/attacks/${p}1.png';
			if (Assets.exists(firstPath))
			{
				s.loadGraphic(firstPath);
			}
			else
			{
				s.makeGraphic(20, 20, p == "elnina" ? flixel.util.FlxColor.ORANGE : flixel.util.FlxColor.CYAN);
			}
			s.x = box.x + box.width * xFrac - s.width * 0.5;
			s.y = box.y + 16;
			state.add(s);

			laninoBalls.push({
				sprite: s,
				vx: initialVx,
				vy: 0.0,
				prefix: p,
				animTimer: 0.0,
				frame: 1
			});
		}

		spawnBall("lanino", 0.6, -12.0);
		timer(3.0, function(_)
		{
			if (isAttackRunning && umbrellaSprite != null)
				spawnBall("elnina", 0.4, 12.0);
		});

		var elapsedAttack:Float = 0.0;
		var step:Float = 1.0 / 60.0;
		var gravity:Float = 320.0;
		var bounceVy:Float = 320.0;

		function tick():Void
		{
			if (!isAttackRunning || umbrellaSprite == null)
			{
				clearLaninoElnina();
				return;
			}

			elapsedAttack += step;
			if (elapsedAttack >= duration)
			{
				clearLaninoElnina();
				spawningFinished = true;
				return;
			}

			if (state.soul != null)
			{
				umbrellaSprite.x = state.soul.x + (state.soul.width * 0.5) - (umbrellaSprite.width * 0.5);
				umbrellaSprite.y = state.soul.y - (umbrellaSprite.height * 0.65);
			}

			for (b in laninoBalls)
			{
				b.animTimer += step;
				if (b.animTimer >= 0.08)
				{
					b.animTimer -= 0.08;
					b.frame = (b.frame % 8) + 1;
					var path = 'assets/costumes/attacks/${b.prefix}${b.frame}.png';
					if (Assets.exists(path))
					{
						b.sprite.loadGraphic(path);
					}
				}

				b.vy += gravity * step;
				b.sprite.x += b.vx * step;
				b.sprite.y += b.vy * step;

				if (b.sprite.x <= box.x)
				{
					b.sprite.x = box.x;
					b.vx = Math.abs(b.vx);
				}
				else if (b.sprite.x + b.sprite.width >= box.x + box.width)
				{
					b.sprite.x = box.x + box.width - b.sprite.width;
					b.vx = -Math.abs(b.vx);
				}

				if (b.vy > 0 && b.sprite.overlaps(umbrellaSprite))
				{
					b.sprite.y = umbrellaSprite.y - b.sprite.height;
					b.vy = -bounceVy;
					var hitOffset:Float = ((b.sprite.x + b.sprite.width * 0.5) - (umbrellaSprite.x + umbrellaSprite.width * 0.5)) / (umbrellaSprite.width * 0.5);
					b.vx = hitOffset * 25.0;
					if (Math.abs(b.vx) < 5.0)
						b.vx = (hitOffset >= 0 ? 5.0 : -5.0);
				}

				if (b.sprite.y + b.sprite.height >= box.y + box.height)
				{
					state.damagePlayer(50);
					if (Assets.exists("assets/sounds/hurt.ogg"))
						FlxG.sound.play("assets/sounds/hurt.ogg");
					clearLaninoElnina();
					spawningFinished = true;
					return;
				}
			}

			timer(step, function(_) { tick(); });
		}

		tick();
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
			timer(1.0, function(_) { if (isAttackRunning) spawnBullet(lane); }, 9);
		}

		timer(10.0, function(_) { spawningFinished = true; });
	}

	private function runRandomButtons():Void
	{
		var spawned:Int = 0;
		timer(0.5, function(_) {
			if (!isAttackRunning) return;
			spawnBullet("random-button");
			spawned++;
			if (spawned >= 5) spawningFinished = true;
		}, 5);
	}

	private function runChaosRing():Void
	{
		var ringIndex:Int = 0;

		function spawnRing():Void
		{
			if (!isAttackRunning) return;

			if (ringIndex >= 3)
			{
				spawningFinished = true;
				return;
			}

			var spadeIndex:Int = 0;
			var localAngle:Float = 0;

			function spawnSpade():Void
			{
				if (!isAttackRunning) return;

				localAngle += 360.0 / 16.0;
				spawnBullet("chaos-ring", localAngle);
				spadeIndex++;

				if (spadeIndex < 16)
				{
					timer(0.15, function(_) { spawnSpade(); });
				}
				else
				{
					ringIndex++;
					timer(1.15, function(_) { spawnRing(); });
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
			if (!isAttackRunning) return;

			if (elapsedAttack >= 10.0)
			{
				timer(1.0, function(_) { spawningFinished = true; });
				return;
			}

			spawnBullet("scythe");
			elapsedAttack += 0.3;
			timer(0.3, function(_) { scheduleNext(); });
		}

		scheduleNext();
	}

	private function runDiamondTarget():Void
	{
		var elapsedAttack:Float = 0;

		function scheduleNextBurst():Void
		{
			if (!isAttackRunning) return;

			if (elapsedAttack >= 10.0)
			{
				timer(1.0, function(_) { spawningFinished = true; });
				return;
			}

			var localAngle:Float = FlxG.random.float(1, 360);
			if (Assets.exists("assets/sounds/attacks/jevilOh.wav"))
				FlxG.sound.play("assets/sounds/attacks/jevilOh.wav");

			var cloneCount:Int = 0;
			function spawnOne():Void
			{
				if (!isAttackRunning) return;

				spawnBullet("diamond-target", localAngle);
				cloneCount++;

				if (cloneCount < 3)
				{
					timer(0.05, function(_) { spawnOne(); });
				}
				else
				{
					elapsedAttack += (3 * 0.05) + 0.2;
					timer(0.05 + 0.2, function(_) { scheduleNextBurst(); });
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
			if (!isAttackRunning) return;

			if (outerStep >= 4)
			{
				spawningFinished = true;
				return;
			}

			var innerStep:Int = 0;

			function runInnerLoop():Void
			{
				if (!isAttackRunning) return;

				spawnBullet("queen-head");
				innerStep++;

				if (innerStep < 4)
				{
					timer(0.2, function(_) { runInnerLoop(); });
				}
				else
				{
					outerStep++;
					timer(5.0, function(_) { runOuterLoop(); });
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
			if (!isAttackRunning) return;

			if (singleCount < 7)
			{
				spawnBullet("boot");
				singleCount++;
				timer(2.0, function(_) { runSingleBoots(); });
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
		if (!isAttackRunning) return;

		if (pairCount >= 3)
		{
			spawningFinished = true;
			return;
		}

		spawnBullet("boot");
		spawnBullet("boot");
		timer(2.0, function(_) { runDoubleBoots(pairCount + 1); });
	}

	private function runAcid():Void
	{
		var elapsedAttack:Float = 0;
		var stepInterval:Float = 0.6;
		var maxDuration:Float = 10.0;

		function runCycle():Void
		{
			if (!isAttackRunning) return;

			if (elapsedAttack >= maxDuration)
			{
				timer(1.0, function(_) { spawningFinished = true; });
				return;
			}

			var burstIdx:Int = 0;
			function spawnThree():Void
			{
				if (!isAttackRunning) return;

				spawnBullet("acid");
				burstIdx++;

				if (burstIdx < 3)
				{
					timer(0.2, function(_) { spawnThree(); });
				}
				else
				{
					elapsedAttack += stepInterval;
					timer(0.2, function(_) { runCycle(); });
				}
			}

			spawnThree();
		}

		runCycle();
	}

	private function runFlyingHeads(useCount:Int):Void
	{
		var hard:Bool = (useCount >= 2);
		var lanes:Array<String> = !hard
			? [
				"flying-head//left",
				"flying-head//left",
				"flying-head//left",
				"flying-head//left"
			]
			: [
				"flying-head//left",
				"flying-head//up",
				"flying-head//left",
				"flying-head//down",
				"flying-head//left",
				"flying-head//up",
				"flying-head//left",
				"flying-head//down"
			];

		var laneIndex:Int = 0;

		function spawnNextHead():Void
		{
			if (!isAttackRunning) return;

			if (laneIndex >= lanes.length)
			{
				timer(1.4, function(_) {
					if (isAttackRunning) spawningFinished = true;
				});
				return;
			}

			spawnBullet(lanes[laneIndex]);
			laneIndex++;
			var delay:Float = hard ? 1.05 : 1.45;
			timer(delay, function(_) { spawnNextHead(); });
		}

		spawnNextHead();

		if (hard)
		{
			var cannonShots:Int = 0;
			function periodicCannon():Void
			{
				if (!isAttackRunning || spawningFinished || cannonShots >= 4) return;
				spawnBullet("arm-cannon-bullet");
				cannonShots++;
				timer(1.6, function(_) { periodicCannon(); });
			}
			timer(1.8, function(_) { periodicCannon(); });
		}
	}

	private function runSpamMail(useCount:Int):Void
	{
		var hard:Bool = (useCount >= 2);
		var interval:Float = hard ? 0.8 : 1.15;
		var totalWaves:Int = hard ? 6 : 4;
		var wave:Int = 0;

		function spawnWave():Void
		{
			if (!isAttackRunning) return;

			if (wave >= totalWaves)
			{
				timer(1.6, function(_) {
					if (isAttackRunning) spawningFinished = true;
				});
				return;
			}

			var roll:Int = FlxG.random.int(0, 2);
			var cargoType:String = switch (roll)
			{
				case 0: "mail-truck//mail";
				case 1: "mail-truck//head";
				default: "mail-truck//bomb";
			};
			spawnBullet(cargoType);

			if (hard && FlxG.random.bool(35))
			{
				spawnBullet("mail-truck//mail");
			}

			wave++;
			timer(interval, function(_) { spawnWave(); });
		}

		spawnWave();
	}

	private function runHeartAttack(useCount:Int):Void
	{
		var hard:Bool = (useCount >= 2);
		var veryHard:Bool = (useCount >= 3);

		spawnBullet(hard ? "chained-heart//hard" : "chained-heart//easy");

		if (veryHard)
		{
			timer(1.4, function(_) {
				if (!isAttackRunning || spawningFinished) return;
				spawnBullet("chained-heart-mini");
				spawnBullet("chained-heart-mini");
			});
		}

		timer(15.0, function(_) {
			if (isAttackRunning) spawningFinished = true;
		});
	}

	private function runCallForYou(useCount:Int):Void
	{
		var hard:Bool = (useCount >= 2);
		var totalBursts:Int = hard ? 5 : 4;
		var burstCount:Int = 0;
		var interval:Float = hard ? 1.5 : 2.0;

		function spawnPipi():Void
		{
			if (!isAttackRunning) return;

			if (burstCount >= totalBursts)
			{
				timer(1.8, function(_) {
					if (isAttackRunning) spawningFinished = true;
				});
				return;
			}

			spawnBullet("pipi");
			if (hard)
				spawnBullet("pipi");

			burstCount++;
			timer(interval, function(_) { spawnPipi(); });
		}

		spawnPipi();
	}

	private function runSpamtonsFace(useCount:Int):Void
	{
		var allDead:Bool = facePartDead[0] && facePartDead[1] && facePartDead[2];
		if (allDead)
		{
			facePartDead = [false, false, false];
			facePartHP = [16, 16, 16];
		}

		var aliveCount:Int = (facePartDead[0] ? 0 : 1)
			+ (facePartDead[1] ? 0 : 1)
			+ (facePartDead[2] ? 0 : 1);
		var isSolo:Bool = (aliveCount == 1);

		if (!facePartDead[0]) spawnBullet("face-part//eyes", isSolo ? 1 : 0);
		if (!facePartDead[1]) spawnBullet("face-part//nose", isSolo ? 1 : 0);
		if (!facePartDead[2]) spawnBullet("face-part//mouth", isSolo ? 1 : 0);

		timer(8.0, function(_) {
			if (isAttackRunning) spawningFinished = true;
		});
	}

	private function runPowerOfNEO(useCount:Int):Void
	{
		spawnBullet("neo-inhale");

		timer(3.0, function(_) {
			if (!isAttackRunning) return;

			var faceCount:Int = 0;
			function fireFaceBullet():Void
			{
				if (!isAttackRunning) return;

				spawnBullet("neo-face-bullet");
				faceCount++;

				if (faceCount < 4)
				{
					timer(0.65, function(_) { fireFaceBullet(); });
				}
				else
				{
					timer(1.2, function(_) {
						if (!isAttackRunning) return;
						timer(2.2, function(_) {
							if (!isAttackRunning) return;
							var dmg:Int = Math.round(GameData.originalBossHealth * 0.05);
							GameData.enemyHealth = Math.max(1, GameData.enemyHealth - dmg);
							spawningFinished = true;
						});
					});
				}
			}

			fireFaceBullet();
		});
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