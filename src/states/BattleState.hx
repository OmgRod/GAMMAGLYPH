package states;

import battle.AttackManager;
import battle.FightController;
import battle.FightData;
import battle.FightRegistry;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.math.FlxRect;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import objects.BossSprite;
import objects.Soul;
import ui.SpeechBubble;
import ui.SpinWheel;
import utils.GameData;

class BattleState extends FlxState
{
	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";

	private static inline var BG_TOTAL_FRAMES:Int = 100;
	private static inline var BOX_TOTAL_FRAMES:Int = 17;
	private static inline var KRIS_BATTLE_FRAMES:Int = 6;
	private static inline var KRIS_BATTLE_SCALE:Float = 2.0;

	private static inline var BOX_SRC_X:Float = 492;
	private static inline var BOX_SRC_Y:Float = 192;
	private static inline var BOX_SIZE:Float = 300;
	private static inline var BOX_BORDER:Float = 6;

	private static inline var BOX_SCREEN_X:Float = (640 - BOX_SIZE) * 0.5;
	private static inline var BOX_SCREEN_Y:Float = (480 - BOX_SIZE) * 0.5;

	private static inline var KRIS_CENTER_X:Float = 78;
	private static inline var KRIS_BOTTOM_Y:Float = 285;
	private static inline var BOSS_CENTER_X:Float = 562;
	private static inline var BOSS_BOTTOM_Y:Float = 285;
	private static inline var HP_LABEL_Y:Float = 312;

	public var bossId:String;
	public var controller:FightController;
	public var bossConfig:BossConfig;
	public var attackManager:AttackManager;
	public var roundCount:Int = 1;

	public var boxBounds:FlxRect;
	public var bossSprite:BossSprite;
	public var soul:Soul;

	private var battleBg:FlxSprite;
	private var bgFrame:Int = 1;

	private var battleBox:FlxSprite;
	private var boxFrame:Int = 1;
	private var boxAnimTimer:FlxTimer;

	private var krisSprite:FlxSprite;
	private var krisFrame:Int = 1;
	private var krisAnimTimer:Float = 0;

	private var krisHpText:FlxText;
	private var bossHpText:FlxText;

	private var spinWheel:SpinWheel;
	private var activeBubble:SpeechBubble;

	private var attacksRemainingInCycle:Int = 0;
	private var flowTimer:FlxTimer;

	public function new(?bossId:String = "king")
	{
		super();
		this.bossId = bossId;
	}

	override public function create():Void
	{
		super.create();

		controller = FightRegistry.getController(bossId);
		bossConfig = controller.getConfig();

		GameData.initBossStats(bossId);
		GameData.enemyHealth = bossConfig.maxHealth;
		GameData.battlePhase = ENEMY;
		GameData.canMoveSoul = true;
		GameData.attackOnHold = false;
		GameData.resetWheelModifiers();
		roundCount = 1;

		if (bossConfig.musicPath != null && bossConfig.musicPath != "")
		{
			FlxG.sound.playMusic(bossConfig.musicPath, 1, true);
		}

		boxBounds = new FlxRect(
			BOX_SCREEN_X + BOX_BORDER,
			BOX_SCREEN_Y + BOX_BORDER,
			BOX_SIZE - (BOX_BORDER * 2),
			BOX_SIZE - (BOX_BORDER * 2)
		);

		battleBg = new FlxSprite();
		loadBgFrame(1);
		add(battleBg);

		battleBox = new FlxSprite();
		loadBoxFrame(1);
		add(battleBox);

		boxAnimTimer = new FlxTimer().start(1 / 30, function(_)
		{
			if (boxFrame < BOX_TOTAL_FRAMES)
			{
				boxFrame++;
				loadBoxFrame(boxFrame);
			}
		}, BOX_TOTAL_FRAMES - 1);

		krisSprite = new FlxSprite();
		loadKrisFrame(1);
		add(krisSprite);

		bossSprite = new BossSprite(bossId, BOSS_CENTER_X, BOSS_BOTTOM_Y);
		add(bossSprite);

		krisHpText = new FlxText(KRIS_CENTER_X - 70, HP_LABEL_Y, 140, "", 16);
		krisHpText.font = FONT_MAIN;
		krisHpText.color = FlxColor.WHITE;
		krisHpText.alignment = CENTER;
		add(krisHpText);

		bossHpText = new FlxText(BOSS_CENTER_X - 70, HP_LABEL_Y, 140, "", 16);
		bossHpText.font = FONT_MAIN;
		bossHpText.color = FlxColor.WHITE;
		bossHpText.alignment = CENTER;
		add(bossHpText);

		soul = new Soul(
			boxBounds.x + (boxBounds.width * 0.5) - 8,
			boxBounds.y + (boxBounds.height * 0.5) - 8,
			boxBounds
		);
		soul.onDeath = triggerGameOver;
		add(soul);

		attackManager = new AttackManager(this);

		spinWheel = new SpinWheel();
		spinWheel.onTriggerBossHurt = onWheelBossHurt;
		spinWheel.onSendAttack = onWheelSpecialAttack;
		spinWheel.onWheelFinished = onWheelFinished;
		spinWheel.onCheckBattleEnd = checkBattleEnd;
		add(spinWheel);

		controller.onBattleStart(this);

		startInitialAttack();
	}

	override public function update(elapsed:Float):Void
	{
		bgFrame = (bgFrame % BG_TOTAL_FRAMES) + 1;
		loadBgFrame(bgFrame);

		krisAnimTimer += elapsed;
		if (krisAnimTimer >= 0.14)
		{
			krisAnimTimer -= 0.14;
			krisFrame = (krisFrame % KRIS_BATTLE_FRAMES) + 1;
			loadKrisFrame(krisFrame);
		}

		super.update(elapsed);

		controller.onUpdate(this, elapsed);

		krisHpText.text = 'HP: ${Math.ceil(GameData.playerHealth)}';
		bossHpText.text = 'HP: ${Math.ceil(GameData.enemyHealth)}';
	}

	override public function destroy():Void
	{
		if (boxAnimTimer != null)
		{
			boxAnimTimer.cancel();
			boxAnimTimer = null;
		}
		if (flowTimer != null)
		{
			flowTimer.cancel();
			flowTimer = null;
		}
		if (activeBubble != null)
		{
			activeBubble.destroy();
			activeBubble = null;
		}
		if (attackManager != null)
		{
			attackManager.clearAll();
		}
		super.destroy();
	}

	private function pad4(num:Int):String
	{
		if (num < 10) return '000$num';
		if (num < 100) return '00$num';
		if (num < 1000) return '0$num';
		return '$num';
	}

	private function loadBgFrame(frame:Int):Void
	{
		battleBg.loadGraphic('assets/costumes/battleBG/BBS_${frame}.png');
		battleBg.setGraphicSize(FlxG.width, FlxG.height);
		battleBg.updateHitbox();
		battleBg.setPosition(0, 0);
	}

	private function loadBoxFrame(frame:Int):Void
	{
		battleBox.loadGraphic('assets/costumes/battleBox/BBS_${pad4(frame)}.png');
		battleBox.scale.set(1, 1);
		battleBox.updateHitbox();
		battleBox.x = BOX_SCREEN_X - BOX_SRC_X;
		battleBox.y = BOX_SCREEN_Y - BOX_SRC_Y;
	}

	private function loadKrisFrame(frame:Int):Void
	{
		krisSprite.loadGraphic('assets/costumes/kris/battle/${frame}.png');
		krisSprite.scale.set(KRIS_BATTLE_SCALE, KRIS_BATTLE_SCALE);
		krisSprite.updateHitbox();
		krisSprite.x = KRIS_CENTER_X - (krisSprite.width * 0.5);
		krisSprite.y = KRIS_BOTTOM_Y - krisSprite.height;
	}

	public function showBossBubble(size:BubbleSize, text:String):Void
	{
		if (activeBubble != null)
		{
			remove(activeBubble, true);
			activeBubble.destroy();
			activeBubble = null;
		}

		var bubble = new SpeechBubble(0, 0, size, text);
		bubble.x = bossSprite.x - bubble.width + 12;
		bubble.y = bossSprite.y - 10;

		if (bubble.x < 8) bubble.x = 8;
		if (bubble.y < 8) bubble.y = 8;

		activeBubble = bubble;
		add(activeBubble);
	}

	private function startInitialAttack():Void
	{
		if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
			return;

		GameData.battlePhase = ENEMY;
		GameData.canMoveSoul = true;
		attacksRemainingInCycle = 0;

		var firstId = bossConfig.initialAttack != null ? bossConfig.initialAttack : "diamond-vertical";
		if (controller != null)
		{
			controller.onAttackStart(this, firstId);
		}
		attackManager.startAttack(firstId, onAttackFinished);
	}

	private function scheduleWheelAfterDelay():Void
	{
		if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
			return;

		flowTimer = new FlxTimer().start(2.0, function(_)
		{
			if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
				return;

			GameData.invertControls = false;
			GameData.attackNerfed = false;
			spinWheel.startSpin();
		});
	}

	private function onWheelFinished():Void
	{
		if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
			return;

		attacksRemainingInCycle = 2;
		runNextCycleAttack();
	}

	private function onWheelSpecialAttack(type:AttackType):Void
	{
		if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
			return;

		GameData.battlePhase = ENEMY;
		GameData.canMoveSoul = true;
		bossSprite.playLaugh(1.2);

		var specialId = (type == IMPOSSIBLE) ? "impossible" : "random-buttons";
		if (controller != null)
		{
			controller.onAttackStart(this, specialId);
		}
		attackManager.startAttack(specialId, function()
		{
			attackManager.clearAll();
			GameData.attackOnHold = false;
			onWheelFinished();
		});
	}

	private function runNextCycleAttack():Void
	{
		if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
			return;

		if (attacksRemainingInCycle <= 0)
		{
			scheduleWheelAfterDelay();
			return;
		}

		attacksRemainingInCycle--;
		roundCount++;

		GameData.battlePhase = ENEMY;
		GameData.canMoveSoul = true;

		var attackId = FightRegistry.pickNextAttack(bossConfig, roundCount);
		if (controller != null)
		{
			controller.onAttackStart(this, attackId);
		}
		attackManager.startAttack(attackId, onAttackFinished);
	}

	private function onAttackFinished():Void
	{
		attackManager.clearAll();

		if (controller != null)
		{
			controller.onTurnEnd(this);
		}

		if (GameData.battlePhase == VICTORY || GameData.battlePhase == GAME_OVER)
			return;

		GameData.invertControls = false;
		GameData.attackNerfed = false;

		if (attacksRemainingInCycle > 0)
		{
			runNextCycleAttack();
		}
		else
		{
			scheduleWheelAfterDelay();
		}
	}

	public function damageBoss(amount:Float):Void
	{
		GameData.enemyHealth -= amount;
		triggerBossHurt(Std.int(amount));
		checkBattleEnd();
	}

	public function healPlayer(amount:Float):Void
	{
		GameData.playerHealth = Math.min(GameData.maxPlayerHealth, GameData.playerHealth + amount);
	}

	public function damagePlayer(amount:Float):Void
	{
		if (soul != null && soul.isInvulnerable)
			return;

		GameData.playerHealth -= amount;

		if (soul != null)
		{
			soul.triggerHurt(2.0);
		}

		if (bossSprite != null)
		{
			bossSprite.playLaugh(1.0);
		}

		checkBattleEnd();
	}

	private function checkBattleEnd():Void
	{
		if (GameData.enemyHealth <= 0)
		{
			GameData.enemyHealth = 0;
			triggerVictory();
		}
		else if (GameData.playerHealth <= 0)
		{
			GameData.playerHealth = 0;
			triggerGameOver();
		}
	}

	private function onWheelBossHurt():Void
	{
		triggerBossHurt(0);
	}

	private function triggerBossHurt(damage:Int):Void
	{
		bossSprite.playHurt(0.6);
		if (controller != null)
		{
			controller.onBossHurt(this, damage);
		}
	}

	private function triggerVictory():Void
	{
		if (GameData.battlePhase == VICTORY) return;
		GameData.battlePhase = VICTORY;
		GameData.canMoveSoul = false;
		if (flowTimer != null) flowTimer.cancel();
		attackManager.clearAll();
		if (activeBubble != null) activeBubble.dismiss();

		controller.onBattleEnd(this, true);
		FlxG.switchState(() -> new VictoryState(bossId));
	}

	private function triggerGameOver():Void
	{
		if (GameData.battlePhase == GAME_OVER) return;
		GameData.battlePhase = GAME_OVER;
		GameData.canMoveSoul = false;
		if (flowTimer != null) flowTimer.cancel();
		attackManager.clearAll();
		if (activeBubble != null) activeBubble.dismiss();

		controller.onBattleEnd(this, false);
		FlxG.switchState(() -> new GameOverState(bossId));
	}
}