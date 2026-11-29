package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.util.FlxAxes;
import ui.BossButton;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;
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
	private var _nav:MenuNav;

	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";

	override public function create():Void
	{
		super.create();

		background = new FlxSprite();
		background.loadGraphic("assets/costumes/fightSelect.png");
		add(background);

		_nav = new MenuNav(() -> FlxG.switchState(() -> new TitleState()));

		createBossButtons();

		backBtn = UIHelper.createBackButton(410, () -> FlxG.switchState(() -> new TitleState()));
		add(backBtn);
		_nav.addButton(backBtn);

		_nav.setFocus(0);
	}

	private function createBossButtons():Void
	{
		var spoilersAllowed:Bool = GameData.spoilersAllowed;

		var row1:Array<BossEntry> = [
			{
				id: "king",
				label: "King",
				spoiler: false,
				onSelect: () -> setupFight("pre-king", 90)
			},
			{
				id: "queen",
				label: "Queen",
				spoiler: false,
				onSelect: () -> setupFight("queen", 90)
			},
			{
				id: "tenna",
				label: "Tenna",
				spoiler: false,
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
				onSelect: () -> setupFight("jevil", 90)
			},
			{
				id: "spamton",
				label: "Spamton\nNEO",
				spoiler: false,
				onSelect: () -> setupFight("spamton", 160)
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

		var visiblePerRow:Int = 0;
		for (e in row1) if (!e.spoiler || spoilersAllowed) visiblePerRow++;

		_nav.cols = visiblePerRow > 0 ? visiblePerRow : 1;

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
			_nav.addBossButton(btn, entry.onSelect);
		}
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

	private function setupFight(room:String, ?playerHp:Null<Float> = null):Void
	{
		UIHelper.playSelect();
		GameData.room = room;
		if (playerHp != null && playerHp > 0)
		{
			GameData.playerHealth = playerHp;
			GameData.maxPlayerHealth = playerHp;
		}
		else
		{
			GameData.playerHealth = 0;
			GameData.maxPlayerHealth = 0;
		}

		trace('Starting fight room "$room"' + (playerHp != null ? ' with custom player HP: $playerHp' : ''));
		FlxG.switchState(() -> new WalkingState(room));
	}

	private function playFail():Void
	{
		FlxG.sound.play("assets/sounds/fail.ogg");
	}
}