package states;

#if NEWGROUNDS_ON
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;
import utils.GameData;
import utils.NewgroundsHelper;

class CloudSaveState extends FlxState
{
	private var _nav:MenuNav;
	private var statusText:FlxText;
	private var activeSlotText:FlxText;

	override public function create():Void
	{
		super.create();

		var bg = new FlxSprite();
		bg.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		add(bg);

		var title = new FlxText(0, 14, FlxG.width, "NEWGROUNDS CLOUD SAVES", 28);
		title.color = FlxColor.YELLOW;
		title.alignment = FlxTextAlign.CENTER;
		UIHelper.stylePixelText(title);
		add(title);

		activeSlotText = new FlxText(0, 48, FlxG.width, "", 14);
		activeSlotText.color = FlxColor.CYAN;
		activeSlotText.alignment = FlxTextAlign.CENTER;
		UIHelper.stylePixelText(activeSlotText);
		add(activeSlotText);
		updateActiveSlotText();

		statusText = new FlxText(20, 355, FlxG.width - 40, "Select a slot to save, load, or clear.", 14);
		statusText.color = 0xFFCCCCCC;
		statusText.alignment = FlxTextAlign.CENTER;
		UIHelper.stylePixelText(statusText);
		add(statusText);

		_nav = new MenuNav(() -> FlxG.switchState(() -> new SettingsState()));

		var panelX:Float = 60;
		var panelW:Int = FlxG.width - 120;
		var panelH:Int = 52;
		var startY:Float = 76;
		var rowSpacing:Float = 64;

		for (slotId in 1...4)
		{
			var y = startY + ((slotId - 1) * rowSpacing);

			var border = new FlxSprite(panelX, y);
			border.makeGraphic(panelW, panelH, FlxColor.WHITE);
			add(border);

			var inner = new FlxSprite(panelX + 2, y + 2);
			inner.makeGraphic(panelW - 4, panelH - 4, 0xFF101010);
			add(inner);

			var slotLabel = new FlxText(panelX + 18, y + 14, 120, 'SLOT $slotId', 18);
			slotLabel.color = FlxColor.YELLOW;
			UIHelper.stylePixelText(slotLabel);
			add(slotLabel);

			var btnY = y + 15;

			var saveBtn = new TextButton(panelX + 175, btnY, "Save", 16, UIHelper.FONT, () -> {
				UIHelper.playSelect();
				setStatus('Saving to Slot $slotId...', FlxColor.YELLOW);
				NewgroundsHelper.saveToCloudSlot(slotId, (ok, msg) -> {
					setStatus(msg, ok ? FlxColor.LIME : FlxColor.RED);
				});
			});
			add(saveBtn);
			_nav.addButton(saveBtn);

			var loadBtn = new TextButton(panelX + 285, btnY, "Load", 16, UIHelper.FONT, () -> {
				UIHelper.playSelect();
				setStatus('Loading Slot $slotId...', FlxColor.YELLOW);
				NewgroundsHelper.loadFromCloudSlot(slotId, (ok, msg) -> {
					setStatus(msg, ok ? FlxColor.LIME : FlxColor.RED);
				});
			});
			add(loadBtn);
			_nav.addButton(loadBtn);

			var clearBtn = new TextButton(panelX + 395, btnY, "Clear", 16, UIHelper.FONT, () -> {
				UIHelper.playSelect();
				setStatus('Clearing Slot $slotId...', FlxColor.YELLOW);
				NewgroundsHelper.clearCloudSlot(slotId, (ok, msg) -> {
					setStatus(msg, ok ? FlxColor.LIME : FlxColor.RED);
				});
			});
			add(clearBtn);
			_nav.addButton(clearBtn);
		}

		var importBtn = new TextButton(0, 290, "Import NG Medals", 16, UIHelper.FONT, () -> {
			UIHelper.playSelect();
			var count = NewgroundsHelper.importMedalsToSave();
			if (count > 0)
				setStatus('Imported $count medal(s) into achievements!', FlxColor.LIME);
			else
				setStatus("No new unlocked medals to import.", FlxColor.WHITE);
		});
		importBtn.x = (FlxG.width - importBtn.width) * 0.5;
		add(importBtn);
		_nav.addButton(importBtn);

		var backBtn = UIHelper.createBackButton(410, () -> FlxG.switchState(() -> new SettingsState()));
		add(backBtn);
		_nav.addButton(backBtn);

		_nav.setFocus(0);
	}

	private function setStatus(msg:String, color:FlxColor):Void
	{
		statusText.text = msg;
		statusText.color = color;
		updateActiveSlotText();
	}

	private function updateActiveSlotText():Void
	{
		var slot = GameData.activeCloudSlot;
		activeSlotText.text = slot > 0 ? 'Active Slot: Slot $slot' : "Active Slot: None (Local)";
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
#end
