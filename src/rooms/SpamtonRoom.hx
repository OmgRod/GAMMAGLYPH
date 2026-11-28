package rooms;

import flixel.FlxG;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxTileFrames;
import flixel.math.FlxPoint;
import openfl.display.BitmapData;
import openfl.geom.Point;
import openfl.geom.Rectangle;
import states.WalkingState;

class SpamtonRoom extends BaseRoom
{
	public static inline var SPAMTON_BASE_X:Float = 1075;
	public static inline var SPAMTON_BASE_Y:Float = 95;
	public static inline var SPAMTON_SCALE:Float = 2.0;

	private var currentRoomX:Float = 0;
	private var currentRoomY:Float = 0;
	private var currentRoomScale:Float = 1.0;

	public function new()
	{
		super();
	}

	override public function onEnter(state:WalkingState):Void
	{
		currentRoomScale = state.roomScale;
		setupNpc(state, "assets/costumes/enemies/map/spamton/1.png", SPAMTON_BASE_X, SPAMTON_BASE_Y);

		if (npcSprite != null)
		{
			var framePaths:Array<String> = [
				"assets/costumes/enemies/map/spamton/1.png",
				"assets/costumes/enemies/map/spamton/2.png",
				"assets/costumes/enemies/map/spamton/3.png"
			];

			var sheetGraphic:FlxGraphic = buildSheetFromFrames(framePaths);
			if (sheetGraphic != null)
			{
				var firstBmp:BitmapData = FlxG.bitmap.add(framePaths[0]).bitmap;
				var frameW:Int = firstBmp.width;
				var frameH:Int = firstBmp.height;

				npcSprite.loadGraphic(sheetGraphic, true, frameW, frameH);
				npcSprite.frames = FlxTileFrames.fromGraphic(sheetGraphic, FlxPoint.get(frameW, frameH));
			}

			npcSprite.animation.add("idle", [0, 1], 8, true);
			npcSprite.animation.play("idle");
			npcSprite.visible = true;
			npcSprite.alpha = 1.0;
		}

		syncNpcTransform();
	}

	override public function onSync(state:WalkingState, roomX:Float, roomY:Float, scale:Float):Void
	{
		super.onSync(state, roomX, roomY, scale);
		currentRoomX = roomX;
		currentRoomY = roomY;
		currentRoomScale = scale;
		syncNpcTransform();
	}

	override public function onScale(state:WalkingState, scale:Float):Void
	{
		super.onScale(state, scale);
		currentRoomScale = scale;
		syncNpcTransform();
	}

	override public function onExit(state:WalkingState):Void
	{
		super.onExit(state);
	}

	private function syncNpcTransform():Void
	{
		if (npcSprite == null) return;

		var finalScale:Float = SPAMTON_SCALE * currentRoomScale;
		npcSprite.scale.set(finalScale, finalScale);
		npcSprite.updateHitbox();

		npcSprite.x = currentRoomX + (SPAMTON_BASE_X * currentRoomScale);
		npcSprite.y = currentRoomY + (SPAMTON_BASE_Y * currentRoomScale);
		npcSprite.visible = true;
		npcSprite.alpha = 1.0;
	}

	private function buildSheetFromFrames(framePaths:Array<String>):FlxGraphic
	{
		if (framePaths == null || framePaths.length == 0) return null;

		var bitmaps:Array<BitmapData> = [];
		var totalWidth:Int = 0;
		var maxHeight:Int = 0;

		for (path in framePaths)
		{
			var graphic:FlxGraphic = FlxG.bitmap.add(path);
			if (graphic == null || graphic.bitmap == null) continue;

			bitmaps.push(graphic.bitmap);
			totalWidth += graphic.bitmap.width;
			if (graphic.bitmap.height > maxHeight)
			{
				maxHeight = graphic.bitmap.height;
			}
		}

		if (bitmaps.length == 0 || totalWidth <= 0 || maxHeight <= 0) return null;

		var sheetBmp:BitmapData = new BitmapData(totalWidth, maxHeight, true, 0x00000000);
		var penX:Int = 0;

		for (bmp in bitmaps)
		{
			var rect:Rectangle = new Rectangle(0, 0, bmp.width, bmp.height);
			sheetBmp.copyPixels(bmp, rect, new Point(penX, 0), null, null, true);
			penX += bmp.width;
		}

		return FlxG.bitmap.add(sheetBmp, false, "spamton_idle_sheet");
	}

	public function triggerCutscene(state:WalkingState):Void
	{
		WalkingState.canWalk = false;

		state.dialogueBox.start([
			{
				text: "* HEY EVERY      !! IT'S ME!!<br>EVERYBODY'S FAVORITE<wait=0.2> [[Number 1 Rated Salesman1997]]!!",
				character: "sneo",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* ...Uh, Kris.<wait=0.25> Why is this weird little trash guy<br>hanging from the ceiling like a broken piñata?",
				character: "sus",
				mood: "confused",
				delay: 0.025 + (1 / 30)
			},
            {
                text: "* CAREFUL WITH THE [[Trash]] TALK,<wait=0.15> [Purple Lizard]!!<br>THIS IS A [[100% Genuine]]<wait=0.2> [[NEO]] BODY!!",
                character: "sneo",
                mood: "normal",
                delay: 0.025 + (1 / 30)
            },
			{
				text: "* Um, excuse me, Mr. Spamton?<wait=0.25><br>Those wires look awfully tangled...<wait=0.2> are you sure that's safe?",
				character: "ral",
				mood: "scared",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* SAFE?!<wait=0.2> KID, I'M PRACTICALLY<wait=0.15> [[Unlimited Bandwidth]]!!<br>WATCH ME FLY!!<wait=0.25> ...JUST AS SOON AS I<wait=0.2> [[Unstick]] MY SHOE!!",
				character: "sneo",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			},
            {
                text: "* Yeah, alright, I've seen enough.<wait=0.2><br>Let's knock this guy off his strings!",
                character: "sus",
                mood: "angry",
                delay: 0.025 + (1 / 30)
            },
            {
                text: "* NOW'S YOUR CHANCE TO BE A<wait=0.2> [[BIG SHOT]]!!<br>[[Hyperlink Blocked.]]",
                character: "sneo",
                mood: "normal",
                delay: 0.025 + (1 / 30)
            }
		], function()
		{
			startFight(state);
		});
	}

	public function startFight(state:WalkingState):Void
	{
		startBattle(state, "spamton");
	}
}