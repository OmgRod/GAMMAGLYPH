package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.util.FlxAxes;
import ui.BossButton;
import ui.TextButton;
import utils.GameData;

typedef BossEntry = {
	var id:String;
	var label:String;
	var spoiler:Bool;
	var onSelect:() -> Void;
}

class FightSelectState extends FlxState
{
	private var background:FlxSprite;
	private var backBtn:TextButton;

	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";

	override public function create():Void
	{
		super.create();

		background = new FlxSprite();
		background.loadGraphic("assets/costumes/fightSelect.png");
		add(background);

		createBossButtons();

		backBtn = new TextButton(0, 0, "Back", 16, FONT_MAIN, () -> {
			playSelect();
			FlxG.switchState(() -> new TitleState());
		});
		backBtn.screenCenter(FlxAxes.X);
		backBtn.y = 460 - (backBtn.height / 2);
		add(backBtn);
	}

	private function createBossButtons():Void
	{
		var spoilersAllowed:Bool = FlxG.save.data.spoilersAllowed != null ? FlxG.save.data.spoilersAllowed : false;

		var row1:Array<BossEntry> = [
			{
				id: "king",
				label: "King",
				spoiler: false,
				onSelect: () -> {
					playSelect();
					setupFight(2800, "pre-king", "red", -250, -50, 120, true, "dark", 90);
				}
			},
			{
				id: "queen",
				label: "Queen",
				spoiler: false,
				onSelect: () -> {
					playSelect();
					setupFight(1510, "queen", "red", -100, -40, 100, true, "dark", 90);
				}
			},
			{
				id: "tenna",
				label: "Tenna",
				spoiler: true,
				onSelect: () -> playFail()
			},
			{
				id: "jackenstein",
				label: "Jackenstein",
				spoiler: true,
				onSelect: () -> playFail()
			},
			{
				id: "flowery",
				label: "Flowery",
				spoiler: true,
				onSelect: () -> playFail()
			}
		];

		var row2:Array<BossEntry> = [
			{
				id: "jevil",
				label: "Jevil",
				spoiler: false,
				onSelect: () -> {
					playSelect();
					setupFight(3400, "jevil", "red", -200, -135, 120, false, "dark", 90, "jevil");
				}
			},
			{
				id: "spamton",
				label: "Spamton\nNEO",
				spoiler: false,
				onSelect: () -> playFail()
			},
			{
				id: "knight",
				label: "The Roaring\nKnight",
				spoiler: true,
				onSelect: () -> playFail()
			},
			{
				id: "gerson",
				label: "Old Man\nGerson",
				spoiler: true,
				onSelect: () -> playFail()
			},
			{
				id: "pink",
				label: "Pink",
				spoiler: true,
				onSelect: () -> playFail()
			}
		];

		spawnRow(row1, 190, spoilersAllowed);
		spawnRow(row2, 320, spoilersAllowed);
	}

	private function spawnRow(entries:Array<BossEntry>, centerY:Float, spoilersAllowed:Bool):Void
	{
		for (i in 0...entries.length)
		{
			var entry = entries[i];
			if (entry.spoiler && !spoilersAllowed)
				continue;

			var centerX:Float = 100 + (i * 110);
			var btn = new BossButton(
				centerX,
				centerY,
				'assets/costumes/enemies/fightSelect/${entry.id}.png',
				entry.label,
				FONT_MAIN,
				entry.onSelect
			);
			add(btn);
		}
	}

	private function setupFight(
		bossHp:Float,
		room:String,
		soulMode:String,
		startX:Float,
		startY:Float,
		roomScale:Float,
		canWalk:Bool,
		worldType:String,
		playerHp:Float,
		dialogue:String = ""
	):Void
	{
		GameData.originalBossHealth = bossHp;
		GameData.enemyHealth = bossHp;
		GameData.room = room;
		GameData.soulMode = soulMode;
		GameData.roomOriginalX = startX;
		GameData.roomOriginalY = startY;
		GameData.playerX = startX;
		GameData.playerY = startY;
		GameData.roomScale = roomScale;
		GameData.canWalk = canWalk;
		GameData.worldType = worldType;
		GameData.playerHealth = playerHp;
		GameData.pendingDialogue = dialogue;

		trace('Starting fight in room "$room" vs HP $bossHp (dialogue: "$dialogue")');
		// TODO: Switch to your WalkingState / OverworldState once created:
		// FlxG.switchState(() -> new WalkingState());
	}

	private function playSelect():Void
	{
		var sfx = FlxG.sound.play("assets/sounds/select.ogg");
		sfx.persist = true;
	}

	private function playFail():Void
	{
		FlxG.sound.play("assets/sounds/fail.ogg");
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
	}
}