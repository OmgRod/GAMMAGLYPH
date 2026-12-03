package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxAxes;
import flixel.util.FlxTimer;
import ui.DialogueBox;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;
import utils.DiscordRPC;
import utils.GameData;

class TitleState extends FlxState
{
	private var background:FlxSprite;
	private var foreground:FlxSprite;
	private var dialogueBox:DialogueBox;
	private var bgIndex:Int = 0;
	private var initialDialogue:Null<String>;
	private var _nav:MenuNav;

	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";

	public function new(?initialDialogue:String)
	{
		super();
		this.initialDialogue = initialDialogue;
	}

	override public function create():Void
	{
		super.create();

		#if desktop
		DiscordRPC.setPresence({
			details: "Title Screen",
			largeImageKey: "icon",
			largeImageText: "GAMMAGLYPH"
		});
		#end

		FlxG.mouse.visible = true;

		background = new FlxSprite();
		background.loadGraphic("assets/costumes/title/bg0.png");
		background.scale.set(2, 2);
		background.updateHitbox();
		add(background);

		foreground = new FlxSprite();
		foreground.loadGraphic("assets/costumes/title.png");
		foreground.screenCenter();
		add(foreground);

		new FlxTimer().start(0.1, (_) -> {
			bgIndex = (bgIndex + 1) % 5;
			background.loadGraphic('assets/costumes/title/bg$bgIndex.png');
		}, 0);

		createMenuButtons();
		createVersionLabel();

		dialogueBox = new DialogueBox();
		add(dialogueBox);

		if (initialDialogue == "data-cleared")
		{
			dialogueBox.start([
				{
					text: "* Your save data has been cleared.",
					delay: 0.025 + (1 / 30)
				}
			]);
		}
	}

	private function createMenuButtons():Void
	{
		var secretUnlocked:Bool = GameData.wins >= 5;

		var items:Array<{label:String, callback:() -> Void, ?enabled:Bool}> = [
			{
				label: "Choose Your Fight",
				callback: () -> {
					UIHelper.playSelect();
					FlxG.switchState(() -> new FightSelectState());
				}
			},
			{
				label: "Settings",
				callback: () -> {
					UIHelper.playSelect();
					FlxG.switchState(() -> new SettingsState());
				}
			},
			{
				label: "Credits",
				callback: () -> {
					UIHelper.playSelect();
					FlxG.switchState(() -> new CreditsState());
				}
			},
			{
				label: "Achievements",
				callback: () -> {
					UIHelper.playSelect();
					FlxG.switchState(() -> new AchievementsState());
				}
			},
			#if NEWGROUNDS_ON
			{
				label: "Leaderboard",
				callback: () -> {
					UIHelper.playSelect();
					FlxG.switchState(() -> new LeaderboardState());
				}
			},
			#end
			#if debug
			{
				label: "Debug Menu",
				callback: () -> {
					UIHelper.playSelect();
					openSubState(new DebugMenuSubState());
				}
			},
			#end
			{
				label: secretUnlocked ? "test_room_donotclick" : "???",
				callback: () -> {
					if (secretUnlocked)
					{
						UIHelper.playSelect();
						FlxG.switchState(() -> new WalkingState("dog-room"));
					}
					else
					{
						FlxG.sound.play("assets/sounds/fail.ogg");
						dialogueBox.start([
							{
								text: "* This feature is currently...<wait=0.4> locked..?<wait=0.5>",
								delay: 0.025 + (1 / 30)
							},
							{
								text: "* Find the [[SECRET]] to unlock it...",
								delay: 0.025 + (1 / 30)
							},
							{
								text: "...",
								delay: (11 / 30)
							}
						]);
					}
				}
			},
			#if desktop
			{
				label: "Quit",
				callback: () -> {
					openfl.system.System.exit(0);
				}
			},
			#end
		];

		var startY:Float = 180;
		var spacing:Float = 28;

		_nav = new MenuNav();
		for (i in 0...items.length)
		{
			var isEnabled:Bool = items[i].enabled != null ? items[i].enabled : true;
			var btn = new TextButton(0, startY + (i * spacing), items[i].label, 16, UIHelper.FONT, () -> {
				if (dialogueBox.isActive)
					return;

				items[i].callback();
			}, isEnabled);
			btn.screenCenter(FlxAxes.X);
			add(btn);
			_nav.addButton(btn);
		}
		_nav.setFocus(0);
	}

	private function createVersionLabel():Void
	{
		var versionString:String = "v2.0";
		#if NEWGROUNDS_ON
		versionString += "\n(Newgrounds Edition)";
		#end

		var versionText = new FlxText(10, 10, 620, versionString, 16);
		versionText.color = 0xFF808080;
		versionText.alignment = FlxTextAlign.RIGHT;
		UIHelper.stylePixelText(versionText);
		add(versionText);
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
}