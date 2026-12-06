package states;

import battle.FightRegistry;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxSubState;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;
import utils.TranslationService;
import utils.GameData;

class PauseSubState extends FlxSubState
{
	private var isBattle:Bool = false;
	private var bossId:String = "";
	private var wasMusicPlaying:Bool = false;
	private var _openGuard:Float = 0.12;
	private var _nav:MenuNav;

	public function new(isBattle:Bool = false, ?bossId:String = "")
	{
		super(0x99000000);
		this.isBattle = isBattle;
		this.bossId = bossId;
	}

	override public function create():Void
	{
		super.create();

		if (isBattle)
		{
			FlxTimer.globalManager.active = false;
			FlxTween.globalManager.active = false;
		}

		if (FlxG.sound.music != null && FlxG.sound.music.playing)
		{
			wasMusicPlaying = true;
			FlxG.sound.music.pause();
		}

		var titleText = new FlxText(0, 100, 0, TranslationService.get("pause.title"), 32);
		UIHelper.stylePixelText(titleText);
		titleText.color = FlxColor.WHITE;
		titleText.setBorderStyle(SHADOW, FlxColor.BLACK, 3);
		titleText.screenCenter(FlxAxes.X);
		add(titleText);

		var continueBtn = new TextButton(0, 185, TranslationService.get("pause.continue"), 20, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			closePause();
		});
		continueBtn.screenCenter(FlxAxes.X);
		add(continueBtn);

		var quitY:Float = 295;

		_nav = new MenuNav(() -> closePause());
		_nav.addButton(continueBtn);

		if (isBattle)
		{
			var restartBtn = new TextButton(0, 240, TranslationService.get("pause.restart"), 20, UIHelper.FONT, () -> {
				UIHelper.playSelect();
				restartBattle();
			});
			restartBtn.screenCenter(FlxAxes.X);
			add(restartBtn);
			_nav.addButton(restartBtn);
		}
		else
		{
			quitY = 240;
		}

		var quitBtn = new TextButton(0, quitY, TranslationService.get("pause.quit"), 20, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			quitToFightSelect();
		});
		quitBtn.screenCenter(FlxAxes.X);
		add(quitBtn);
		_nav.addButton(quitBtn);

		#if debug
		var debugBtn = new TextButton(0, quitY + 55, TranslationService.get("pause.debug_menu"), 20, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			openSubState(new DebugMenuSubState());
		});
		debugBtn.screenCenter(FlxAxes.X);
		add(debugBtn);
		_nav.addButton(debugBtn);
		#end

		_nav.setFocus(0);
	}

	private function closePause():Void
	{
		if (isBattle)
		{
			FlxTimer.globalManager.active = true;
			FlxTween.globalManager.active = true;
		}

		if (wasMusicPlaying && FlxG.sound.music != null)
		{
			FlxG.sound.music.resume();
		}
		close();
	}

	private function restartBattle():Void
	{
		FlxTimer.globalManager.active = true;
		FlxTween.globalManager.active = true;

		var controller = FightRegistry.getController(bossId);
		var config = controller.getConfig();

		GameData.enemyHealth = config.maxHealth;
		GameData.originalBossHealth = config.maxHealth;
		GameData.resetWheelModifiers();
		GameData.battlePhase = ENEMY;
		GameData.canMoveSoul = true;
		GameData.attackOnHold = false;

		if (GameData.maxPlayerHealth > 0)
		{
			GameData.playerHealth = GameData.maxPlayerHealth;
		}
		else
		{
			GameData.playerHealth = config.defaultPlayerHealth;
			GameData.maxPlayerHealth = config.defaultPlayerHealth;
		}

		if (FlxG.sound.music != null)
		{
			FlxG.sound.music.stop();
		}

		FlxG.switchState(() -> new BattleState(bossId));
	}

	private function quitToFightSelect():Void
	{
		FlxTimer.globalManager.active = true;
		FlxTween.globalManager.active = true;

		if (FlxG.sound.music != null)
		{
			FlxG.sound.music.stop();
		}
		FlxG.switchState(() -> new FightSelectState());
	}

	override public function update(elapsed:Float):Void
	{
		if (_openGuard > 0)
		{
			_openGuard -= elapsed;
			return;
		}

		super.update(elapsed);

		if (_nav != null) _nav.update(elapsed);

		var cancelPressed = FlxG.keys.justPressed.ESCAPE
			|| FlxG.keys.justPressed.P
			|| (FlxG.gamepads.lastActive != null && FlxG.gamepads.lastActive.justPressed.START);

		if (cancelPressed)
		{
			closePause();
		}
	}

	override public function destroy():Void
	{
		if (_nav != null) _nav.destroy();
		super.destroy();
	}
}
