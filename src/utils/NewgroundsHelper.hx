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

	public static function unlockMedal(medalId:Int):Void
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

		unlockMedal(getMedalIdForBoss(bossId));
		#end

		trace('[Newgrounds] Reported win for $bossId (medal ${getMedalIdForBoss(bossId)})');
	}
}