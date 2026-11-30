package utils;

#if NEWGROUNDS_ON
import io.newgrounds.NG;
#end
import ui.MedalToastOverlay;

class NewgroundsHelper
{
	public static inline var ENABLE_NEWGROUNDS:Bool = true;
	public static inline var WINS_SCOREBOARD_ID:Int = 16047;

	private static var unlockAttempted:Map<Int, Bool> = new Map();
	private static var scoreBoardsLoaded:Bool = false;

	public static function getMedalIdForBoss(bossId:String):Int
	{
		return switch (bossId.toLowerCase())
		{
			case "king": 91217;
			case "jevil": 91218;
			case "queen": 91291;
			case "spamton": 94783;
			case "tenna": 94781;
			case "knight": 94780;
			case "jackenstein": 94779;
			case "gerson": 94778;
			case "flowery": 94777;
			case "pink": 94782;
			default: -1;
		};
	}

	public static function unlockMedal(medalId:Int, showToast:Bool = true):Void
	{
		if (!ENABLE_NEWGROUNDS || medalId == -1)
			return;

		#if NEWGROUNDS_ON
		if (NG.core != null && NG.core.loggedIn && NG.core.medals != null)
		{
			var medal = NG.core.medals.get(medalId);
			if (medal != null && !medal.unlocked && !unlockAttempted.exists(medalId))
			{
				unlockAttempted.set(medalId, true);
				medal.sendUnlock();
				if (showToast)
					MedalToastOverlay.showMedal(medalId, medal.name, medal.description);
				trace('[Newgrounds] Sent unlock for medal $medalId');
			}
		}
		#end
	}

	private static function tryPostWinScore():Void
	{
		#if NEWGROUNDS_ON
		if (NG.core == null || !NG.core.loggedIn || NG.core.scoreBoards == null)
			return;

		try
		{
			var board = NG.core.scoreBoards.get(WINS_SCOREBOARD_ID);
			if (board != null)
			{
				board.postScore(1);
				trace('[Newgrounds] Posted +1 to board $WINS_SCOREBOARD_ID');
			}
		}
		catch (e:Dynamic)
		{
			trace('[Newgrounds] Skipped score post (scoreBoards not ready): $e');
		}
		#end
	}

	public static function reportWin(bossId:String):Void
	{
		if (!ENABLE_NEWGROUNDS)
			return;

		#if NEWGROUNDS_ON
		if (NG.core != null && NG.core.loggedIn)
		{
			if (!scoreBoardsLoaded && NG.core.scoreBoards != null)
			{
				NG.core.scoreBoards.loadList(function(_)
				{
					scoreBoardsLoaded = true;
					tryPostWinScore();
				});
			}
			else
			{
				tryPostWinScore();
			}
		}

		#end

		trace('[Newgrounds] Reported win for $bossId');
	}

	public static function importMedalsToSave():Int
	{
		var imported:Int = 0;
		#if NEWGROUNDS_ON
		if (NG.core == null || !NG.core.loggedIn || NG.core.medals == null)
			return 0;

		for (def in AchievementHelper.ACHIEVEMENTS)
		{
			var medal = NG.core.medals.get(def.medalId);
			if (medal != null && medal.unlocked)
			{
				if (GameData.unlockAchievement(def.id))
					imported++;
			}
		}
		#end
		return imported;
	}

	private static var saveSlotsLoaded:Bool = false;

	public static function saveToCloudSlot(slotId:Int, ?onComplete:(Bool, String) -> Void):Void
	{
		#if NEWGROUNDS_ON
		if (NG.core == null || !NG.core.loggedIn || NG.core.saveSlots == null)
		{
			if (onComplete != null) onComplete(false, "Not logged in to Newgrounds.");
			return;
		}

		var doSave = () -> {
			var slot = NG.core.saveSlots.get(slotId);
			if (slot == null)
			{
				if (onComplete != null) onComplete(false, 'Slot $slotId not found.');
				return;
			}
			slot.save(GameData.exportSaveJson(), function(outcome)
			{
				switch (outcome)
				{
					case SUCCESS:
						GameData.activeCloudSlot = slotId;
						if (onComplete != null) onComplete(true, 'Saved to Slot $slotId!');
					case FAIL(err):
						if (onComplete != null) onComplete(false, 'Save failed: $err');
				}
			});
		};

		if (!saveSlotsLoaded)
		{
			NG.core.saveSlots.loadList(function(_)
			{
				saveSlotsLoaded = true;
				doSave();
			});
		}
		else
		{
			doSave();
		}
		#else
		if (onComplete != null) onComplete(false, "Newgrounds is not enabled.");
		#end
	}

	public static function loadFromCloudSlot(slotId:Int, ?onComplete:(Bool, String) -> Void):Void
	{
		#if NEWGROUNDS_ON
		if (NG.core == null || !NG.core.loggedIn || NG.core.saveSlots == null)
		{
			if (onComplete != null) onComplete(false, "Not logged in to Newgrounds.");
			return;
		}

		var doLoad = () -> {
			var slot = NG.core.saveSlots.get(slotId);
			if (slot == null)
			{
				if (onComplete != null) onComplete(false, 'Slot $slotId not found.');
				return;
			}
			if (slot.isEmpty())
			{
				if (onComplete != null) onComplete(false, 'Slot $slotId is empty.');
				return;
			}
			slot.load(function(outcome)
			{
				switch (outcome)
				{
					case SUCCESS(data):
						if (GameData.importSaveJson(data))
						{
							GameData.activeCloudSlot = slotId;
							importMedalsToSave();
							if (onComplete != null) onComplete(true, 'Loaded Slot $slotId!');
						}
						else
						{
							if (onComplete != null) onComplete(false, 'Slot $slotId data invalid.');
						}
					case FAIL(err):
						if (onComplete != null) onComplete(false, 'Load failed: $err');
				}
			});
		};

		if (!saveSlotsLoaded)
		{
			NG.core.saveSlots.loadList(function(_)
			{
				saveSlotsLoaded = true;
				doLoad();
			});
		}
		else
		{
			doLoad();
		}
		#else
		if (onComplete != null) onComplete(false, "Newgrounds is not enabled.");
		#end
	}

	public static function clearCloudSlot(slotId:Int, ?onComplete:(Bool, String) -> Void):Void
	{
		#if NEWGROUNDS_ON
		if (NG.core == null || !NG.core.loggedIn || NG.core.saveSlots == null)
		{
			if (onComplete != null) onComplete(false, "Not logged in to Newgrounds.");
			return;
		}

		var doClear = () -> {
			var slot = NG.core.saveSlots.get(slotId);
			if (slot == null)
			{
				if (onComplete != null) onComplete(false, 'Slot $slotId not found.');
				return;
			}
			slot.clear(function(outcome)
			{
				switch (outcome)
				{
					case SUCCESS:
						if (GameData.activeCloudSlot == slotId)
							GameData.activeCloudSlot = 0;
						if (onComplete != null) onComplete(true, 'Cleared Slot $slotId!');
					case FAIL(err):
						if (onComplete != null) onComplete(false, 'Clear failed: $err');
				}
			});
		};

		if (!saveSlotsLoaded)
		{
			NG.core.saveSlots.loadList(function(_)
			{
				saveSlotsLoaded = true;
				doClear();
			});
		}
		else
		{
			doClear();
		}
		#else
		if (onComplete != null) onComplete(false, "Newgrounds is not enabled.");
		#end
	}
}