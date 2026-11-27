package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxAxes;
import flixel.util.FlxTimer;
import ui.DialogueBox;
import ui.TextButton;

class TitleState extends FlxState
{
	private var background:FlxSprite;
	private var foreground:FlxSprite;
	private var dialogueBox:DialogueBox;
	private var bgIndex:Int = 0;

	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";

	override public function create():Void
	{
		super.create();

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

		// Must be added LAST so it renders on top of all buttons
		dialogueBox = new DialogueBox();
		add(dialogueBox);
	}

	private function createMenuButtons():Void
	{
		var wins:Int = FlxG.save.data.wins != null ? FlxG.save.data.wins : 0;
		var secretUnlocked:Bool = wins >= 10;

		var items:Array<{label:String, callback:() -> Void, ?enabled:Bool}> = [
			{
				label: "Choose Your Fight",
				callback: () -> {
					playSelect();
					FlxG.switchState(() -> new FightSelectState());
				}
			},
			{
				label: "Settings",
				callback: () -> {
					playSelect();
					FlxG.switchState(() -> new SettingsState());
				}
			},
			{
				label: "Credits",
				callback: () -> {
					playSelect();
					FlxG.switchState(() -> new CreditsState());
				}
			},
			#if NEWGROUNDS_ON
			{
				label: "Leaderboard",
				callback: () -> {
					playSelect();
				}
			},
			#end
			{
				label: secretUnlocked ? "test_room_donotclick" : "???",
				callback: () -> {
					if (secretUnlocked)
					{
						playSelect();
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

		for (i in 0...items.length)
		{
			var isEnabled:Bool = items[i].enabled != null ? items[i].enabled : true;
			var btn = new TextButton(0, startY + (i * spacing), items[i].label, 16, FONT_MAIN, () -> {
				if (dialogueBox.isActive)
					return;

				items[i].callback();
			}, isEnabled);
			btn.screenCenter(FlxAxes.X);
			add(btn);
		}
	}

	private function playSelect():Void
	{
		var sfx = FlxG.sound.play("assets/sounds/select.ogg");
		sfx.persist = true;
	}

	private function createVersionLabel():Void
	{
		var versionString:String = "v2.0";
		#if NEWGROUNDS_ON
		versionString += "\n(Newgrounds Edition)";
		#end

		var versionText = new FlxText(10, 10, 620, versionString, 16);
		versionText.font = FONT_MAIN;
		versionText.color = 0xFF808080;
		versionText.alignment = FlxTextAlign.RIGHT;
		versionText.antialiasing = false;
		versionText.textField.antiAliasType = openfl.text.AntiAliasType.NORMAL;
		versionText.textField.sharpness = 400;
		add(versionText);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
	}
}