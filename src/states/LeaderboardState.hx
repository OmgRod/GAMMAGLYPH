package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import openfl.utils.Assets;
import ui.MenuNav;
import ui.TextButton;
import ui.UIHelper;
#if NEWGROUNDS_ON
import io.newgrounds.NG;
import io.newgrounds.objects.Score;
import io.newgrounds.objects.ScoreBoard;
import utils.NewgroundsHelper;
#end

class LeaderboardState extends FlxState
{
	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";
	private static inline var ROW_BG_PATH:String = "assets/costumes/leaderboardUserRow.png";

	private static inline var START_Y:Float = 88;
	private static inline var ROW_SPACING:Float = 30;

	private var background:FlxSprite;
	private var statusText:FlxText;
	private var rowsGroup:FlxGroup;
	private var backBtn:TextButton;
	private var spawnTimer:FlxTimer;
	private var isDestroyed:Bool = false;
	private var _nav:MenuNav;

	override public function create():Void
	{
		super.create();

		FlxG.mouse.visible = true;

		background = new FlxSprite(0, 0);
		background.loadGraphic("assets/costumes/leaderboard.png");
		add(background);

		rowsGroup = new FlxGroup();
		add(rowsGroup);

		statusText = new FlxText(0, 220, FlxG.width, "Loading scores...", 16);
		statusText.font = FONT_MAIN;
		statusText.color = FlxColor.WHITE;
		statusText.alignment = CENTER;
		add(statusText);

		backBtn = UIHelper.createBackButton(415, () -> {
			FlxG.switchState(() -> new TitleState());
		}, 20);
		add(backBtn);

		_nav = new MenuNav(() -> FlxG.switchState(() -> new TitleState()));
		_nav.addButton(backBtn);
		_nav.setFocus(0);

		fetchNewgroundsLeaderboard();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (_nav != null) _nav.update(elapsed);
	}

	private function fetchNewgroundsLeaderboard():Void
	{
		#if NEWGROUNDS_ON
		if (NG.core == null)
		{
			statusText.text = "Newgrounds not initialized.";
			return;
		}

		NG.core.scoreBoards.loadList(function(outcome)
		{
			if (isDestroyed || !active)
				return;

			var board:ScoreBoard = NG.core.scoreBoards.get(NewgroundsHelper.WINS_SCOREBOARD_ID);
			if (board == null)
			{
				statusText.text = 'Scoreboard ${NewgroundsHelper.WINS_SCOREBOARD_ID} not found.';
				return;
			}

			board.onUpdate.addOnce(function()
			{
				if (isDestroyed || !active)
					return;

				if (board.scores == null || board.scores.length == 0)
				{
					statusText.text = "No scores yet!";
					return;
				}

				statusText.visible = false;
				populateRows(board.scores);
			});

			board.requestScores(10);
		});
		#else
		statusText.text = "Leaderboard only available on Newgrounds.";
		#end
	}

	#if NEWGROUNDS_ON
	private function populateRows(scores:Array<Score>):Void
	{
		var index:Int = 0;
		var maxRows:Int = Std.int(Math.min(10, scores.length));
		var hasRowAsset:Bool = Assets.exists(ROW_BG_PATH);

		spawnTimer = new FlxTimer().start(0.08, function(_)
		{
			if (isDestroyed || !active || index >= maxRows)
				return;

			var entry:Score = scores[index];
			if (entry == null)
			{
				index++;
				return;
			}

			var playerName:String = (entry.user != null && entry.user.name != null) ? entry.user.name : "Player";
			var wins:Int = entry.value;

			var rowY:Float = START_Y + (index * ROW_SPACING);

			var rowBg = new FlxSprite(0, rowY);
			if (hasRowAsset)
			{
				rowBg.loadGraphic(ROW_BG_PATH);
			}
			else
			{
				rowBg.makeGraphic(420, 26, 0xFF222222);
			}
			rowBg.screenCenter(FlxAxes.X);
			rowsGroup.add(rowBg);

			var label = new FlxText(rowBg.x, rowY, rowBg.width - 10, '$playerName - $wins wins', 16);
			label.font = FONT_MAIN;
			label.color = FlxColor.WHITE;
			label.alignment = LEFT;
			label.antialiasing = false;
			label.textField.antiAliasType = openfl.text.AntiAliasType.NORMAL;
			label.textField.sharpness = 400;
			label.y = rowBg.y + (rowBg.height - label.height) * 0.5;
            label.screenCenter(X);
			rowsGroup.add(label);

			index++;
		}, maxRows);
	}
	#end

	override public function destroy():Void
	{
		if (_nav != null) _nav.destroy();
		isDestroyed = true;
		if (spawnTimer != null)
		{
			spawnTimer.cancel();
			spawnTimer = null;
		}
		super.destroy();
	}
}
