package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import ui.BossButton;
import ui.DialogueBox;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;
import utils.GameData;
import utils.DebugSettings;
import utils.TranslationService;

typedef BossEntry = {
	var id:String;
	var label:String;
	var spoiler:Bool;
	var onSelect:() -> Void;
}

class FightSelectState extends FlxState
{
	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";
	private static inline var BUTTON_SCALE:Float = 0.85;
	private static inline var SIDE_MARGIN:Float = 48;
	private static inline var MAX_SPACING:Float = 110;
	private static inline var ROW1_Y:Float = 190;
	private static inline var ROW2_Y:Float = 320;

	private var background:FlxSprite;
	private var backBtn:TextButton;
	private var _nav:MenuNav;
	private var dialogueBox:DialogueBox;

	override public function create():Void
	{
		super.create();

		utils.DiscordHelper.setPresence("Selecting a Fight");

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
				label: "boss.name.king",
				spoiler: false,
				onSelect: () -> setupFight("pre-king", 90)
			},
			{
				id: "queen",
				label: "boss.name.queen",
				spoiler: false,
				onSelect: () -> setupFight("queen", 90)
			},
			{
				id: "tenna",
				label: "boss.name.tenna",
				spoiler: false,
				onSelect: () -> setupFight("tenna", 160)
			},
			{
				id: "jackenstein",
				label: "boss.name.jackenstein",
				spoiler: true,
				onSelect: () -> playFail()
			},
			{
				id: "flowery",
				label: "boss.name.flowery",
				spoiler: true,
				onSelect: () -> playFail()
			}
		];

		if (DebugSettings.previewBosses)
		{
			row1.push({
				id: "ch6-boss",
				label: "boss.name.ch6_boss",
				spoiler: true,
				onSelect: () -> playFail()
			});
			row1.push({
				id: "ch7-boss",
				label: "boss.name.ch7_boss",
				spoiler: true,
				onSelect: () -> playFail()
			});
		}

		var row2:Array<BossEntry> = [
			{
				id: "jevil",
				label: "boss.name.jevil",
				spoiler: false,
				onSelect: () -> setupFight("jevil", 90)
			},
			{
				id: "spamton",
				label: "boss.name.spamton",
				spoiler: false,
				onSelect: () -> setupFight("spamton", 160)
			},
			{
				id: "knight",
				label: "boss.name.knight",
				spoiler: false,
				onSelect: () -> setupFight("knight", 160)
			},
			{
				id: "gerson",
				label: "boss.name.gerson",
				spoiler: true,
				onSelect: () -> playFail()
			},
			{
				id: "pink",
				label: "boss.name.pink",
				spoiler: true,
				onSelect: () -> playFail()
			}
		];

		if (DebugSettings.previewBosses)
		{
			row2.push({
				id: "ch6-secret",
				label: "boss.name.ch6_secret",
				spoiler: true,
				onSelect: () -> playFail()
			});
			row2.push({
				id: "ch7-secret",
				label: "boss.name.ch7_secret",
				spoiler: true,
				onSelect: () -> playFail()
			});
		}

		var visiblePerRow:Int = 0;
		for (e in row1) if (!e.spoiler || spoilersAllowed) visiblePerRow++;

		_nav.cols = visiblePerRow > 0 ? visiblePerRow : 1;

		spawnRow(row1, ROW1_Y, spoilersAllowed, row1, false);
		spawnRow(row2, ROW2_Y, spoilersAllowed, row1, true);

		dialogueBox = new DialogueBox();
		add(dialogueBox);
	}

	private function isBossUnlocked(index:Int, row1:Array<BossEntry>, isSecretRow:Bool):{ unlocked:Bool, reason:String }
	{
		if (DebugSettings.disableProgression)
			return { unlocked: true, reason: "" };
		if (!isSecretRow)
		{
			if (index == 0)
				return { unlocked: true, reason: "" };
			var prev = row1[index - 1];
			var wins = GameData.getBossWins(prev.id);
			if (wins >= 1)
				return { unlocked: true, reason: "" };
			var reqName = StringTools.replace(TranslationService.get(prev.label), "\n", " ");
			return {
				unlocked: false,
				reason: TranslationService.get("fight_select.unlock_main", [reqName])
			};
		}
		else
		{
			if (index < row1.length)
			{
				var normalBoss = row1[index];
				var wins = GameData.getBossWins(normalBoss.id);
				if (wins >= 3)
					return { unlocked: true, reason: "" };
				var normalUnlocked = isBossUnlocked(index, row1, false).unlocked;
				var reqName = normalUnlocked ? StringTools.replace(TranslationService.get(normalBoss.label), "\n", " ") : TranslationService.get("fight_select.chapter_boss", [index + 1]);
				return {
					unlocked: false,
					reason: TranslationService.get("fight_select.unlock_secret", [reqName, wins])
				};
			}
			return { unlocked: true, reason: "" };
		}
	}

	private function spawnRow(entries:Array<BossEntry>, labelY:Float, spoilersAllowed:Bool, row1:Array<BossEntry>, isSecretRow:Bool):Void
	{
		var visibleEntries:Array<BossEntry> = [
			for (entry in entries)
				if (!entry.spoiler || spoilersAllowed) entry
		];

		var count:Int = visibleEntries.length;
		if (count == 0) return;

		var maxSpan:Float = FlxG.width - (SIDE_MARGIN * 2);
		var spacing:Float = count > 1 ? Math.min(MAX_SPACING, maxSpan / (count - 1)) : 0;
		var totalWidth:Float = spacing * (count - 1);
		var startX:Float = (FlxG.width - totalWidth) * 0.5;

		for (i in 0...count)
		{
			var entry = visibleEntries[i];
			var centerX:Float = startX + (i * spacing);
			var origIndex = entries.indexOf(entry);
			var unlockInfo = isBossUnlocked(origIndex, row1, isSecretRow);
			var displayLabel = unlockInfo.unlocked ? TranslationService.get(entry.label) : "???";
			var clickAction = unlockInfo.unlocked ? entry.onSelect : () -> {
				UIHelper.playSelect();
				dialogueBox.start([{ text: unlockInfo.reason }]);
			};

			var btn = new BossButton(
				centerX,
				labelY,
				'assets/costumes/enemies/fightSelect/${entry.id}.png',
				displayLabel,
				FONT_MAIN,
				clickAction,
				BUTTON_SCALE,
				!unlockInfo.unlocked
			);
			add(btn);
			_nav.addBossButton(btn, clickAction);
		}
	}

	override public function update(elapsed:Float):Void
	{
		var wasDialogueActive = dialogueBox != null && dialogueBox.isActive;
		super.update(elapsed);
		if (wasDialogueActive || (dialogueBox != null && dialogueBox.isActive))
			return;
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