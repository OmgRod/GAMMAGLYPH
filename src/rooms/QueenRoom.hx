package rooms;

import flixel.FlxG;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxTileFrames;
import flixel.math.FlxPoint;
import openfl.display.BitmapData;
import openfl.geom.Point;
import openfl.geom.Rectangle;
import states.WalkingState;

class QueenRoom extends BaseRoom
{
	public static inline var QUEEN_BASE_X:Float = 1075;
	public static inline var QUEEN_BASE_Y:Float = 95;
	public static inline var QUEEN_SCALE:Float = 2.0;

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
		setupNpc(state, "assets/costumes/enemies/map/queen/1.png", QUEEN_BASE_X, QUEEN_BASE_Y);

		if (npcSprite != null)
		{
			var framePaths:Array<String> = [
				"assets/costumes/enemies/map/queen/1.png",
				"assets/costumes/enemies/map/queen/2.png",
				"assets/costumes/enemies/map/queen/3.png",
				"assets/costumes/enemies/map/queen/4.png"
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

			npcSprite.animation.add("chair_spin", [0, 1, 2, 3], 15, true);
			npcSprite.animation.play("chair_spin");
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

		var finalScale:Float = QUEEN_SCALE * currentRoomScale;
		npcSprite.scale.set(finalScale, finalScale);
		npcSprite.updateHitbox();

		npcSprite.x = currentRoomX + (QUEEN_BASE_X * currentRoomScale);
		npcSprite.y = currentRoomY + (QUEEN_BASE_Y * currentRoomScale);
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

		return FlxG.bitmap.add(sheetBmp, false, "queen_chair_spin_sheet");
	}

	public function triggerCutscene(state:WalkingState):Void
	{
		WalkingState.canWalk = false;

		state.dialogueBox.start([
			{
				text: "* Greetings Little Lightners",
				character: "q",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* I Have Prepared A 100% Organic Free-Range Ass-Kicking",
				character: "q",
				mood: "smug",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Hell yeah!<wait=0.2> Finally,<wait=0.05> some good food!",
				character: "sus",
				mood: "crazy",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Wait,<wait=0.05> Susie,<wait=0.05> I don't think she means literal food...",
				character: "ral",
				mood: "scared",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Um, Queen?<wait=0.2> Is an 'ass-kicking' really certified organic?",
				character: "ral",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Yes",
				character: "q",
				mood: "bro",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* It Is High In Fiber And Low In Your Chances Of Survival",
				character: "q",
				mood: "happy",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Whatever!<wait=0.2> Bring it on,<wait=0.05> space scale!",
				character: "sus",
				mood: "angry",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* LMAO",
				character: "q",
				mood: "lmao",
				delay: 0.025 + (1 / 30)
			}
		], function()
		{
			startFight(state);
		});
	}

	public function startFight(state:WalkingState):Void
	{
		startBattle(state, "queen");
	}
}