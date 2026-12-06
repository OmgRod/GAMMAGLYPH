package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;
import utils.TranslationService;

class BasePostBattleState extends FlxState
{
	public var bossId:String;
	private var bgPath:String;
	private var musicPath:String;

	private var bg:FlxSprite;
	private var retryBtn:TextButton;
	private var quitBtn:TextButton;
	private var _nav:MenuNav;

	public function new(bossId:String, bgPath:String, musicPath:String)
	{
		super();
		this.bossId = bossId;
		this.bgPath = bgPath;
		this.musicPath = musicPath;
	}

	override public function create():Void
	{
		super.create();

		FlxG.camera.scroll.set(0, 0);

		stopMusic();
		if (musicPath != null && musicPath != "")
		{
			FlxG.sound.playMusic(musicPath, 1, true);
		}

		bg = new FlxSprite(0, 0);
		bg.loadGraphic(bgPath);
		bg.setGraphicSize(FlxG.width, FlxG.height);
		bg.updateHitbox();
		add(bg);

		var cx:Float = FlxG.width * 0.5;
		var cy:Float = FlxG.height * 0.5;

		retryBtn = new TextButton(0, cy + 50, TranslationService.get("post_battle.retry"), 24, UIHelper.FONT, onRetryClicked);
		retryBtn.x = cx - (retryBtn.width * 0.5);
		add(retryBtn);

		quitBtn = new TextButton(0, retryBtn.y + retryBtn.height + 20, TranslationService.get("post_battle.quit"), 24, UIHelper.FONT, onQuitClicked);
		quitBtn.x = cx - (quitBtn.width * 0.5);
		add(quitBtn);

		_nav = new MenuNav();
		_nav.addButton(retryBtn);
		_nav.addButton(quitBtn);
		_nav.setFocus(0);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (_nav != null) _nav.update(elapsed);
	}

	override public function destroy():Void
	{
		if (_nav != null) _nav.destroy();
		super.destroy();
	}

	private function onRetryClicked():Void
	{
		stopMusic();
		FlxG.switchState(() -> new BattleState(bossId));
	}

	private function onQuitClicked():Void
	{
		stopMusic();
		FlxG.switchState(() -> new TitleState());
	}

	private function stopMusic():Void
	{
		if (FlxG.sound.music != null)
		{
			FlxG.sound.music.stop();
		}
	}
}
