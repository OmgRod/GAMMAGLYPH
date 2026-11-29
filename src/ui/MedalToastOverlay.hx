package ui;

import flixel.FlxG;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.display.DisplayObject;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.text.TextField;
import openfl.text.TextFieldAutoSize;
import openfl.text.TextFormat;
import openfl.utils.Assets;

private enum ToastPhase
{
	SLIDE_IN;
	HOLD;
	SLIDE_OUT;
}

typedef ToastPayload =
{
	var name:String;
	var description:String;
	var ?icon:DisplayObject;
}

class MedalToastOverlay extends Sprite
{
	private static inline var FONT_PATH:String = "assets/fonts/determination.ttf";
	private static inline var BASE_MARGIN_X:Float = 12;
	private static inline var BASE_MARGIN_Y:Float = 12;
	private static inline var PANEL_WIDTH:Float = 290;
	private static inline var MIN_PANEL_HEIGHT:Float = 64;
	private static inline var ICON_SIZE:Float = 42;
	private static inline var SLIDE_DURATION:Float = 0.35;
	private static inline var HOLD_DURATION:Float = 4.0;

	private static var queue:Array<ToastPayload> = [];
	private static var activeToast:MedalToastOverlay = null;

	private var phase:ToastPhase = SLIDE_IN;
	private var phaseTime:Float = 0;
	private var panelHeight:Float = MIN_PANEL_HEIGHT;
	private var targetX:Float = BASE_MARGIN_X;
	private var targetY:Float = BASE_MARGIN_Y;
	private var offscreenX:Float;

	public static function show(medalName:String, medalDescription:String, ?icon:DisplayObject):Void
	{
		if (medalName == null || medalName == "")
		{
			#if NEWGROUNDS_ON
			medalName = "Medal Unlocked!";
			#else
			medalName = "Achievement Unlocked!";
			#end
		}
		if (medalDescription == null)
			medalDescription = "";

		queue.push({
			name: medalName,
			description: medalDescription,
			icon: icon
		});
		pumpQueue();
	}

	public static function showAchievement(achievementId:String, achievementName:String, achievementDescription:String):Void
	{
		var iconDisp:DisplayObject = null;
		var iconPath:String = 'assets/medals/$achievementId.png';

		if (Assets.exists(iconPath))
		{
			var bmpData:BitmapData = Assets.getBitmapData(iconPath);
			if (bmpData != null)
			{
				var bmp = new Bitmap(bmpData);
				bmp.smoothing = false;
				iconDisp = bmp;
			}
		}

		show(achievementName, achievementDescription, iconDisp);
	}
    
    public static function showMedal(medalId:Int, medalName:String, medalDescription:String):Void
	{
		var iconDisp:DisplayObject = null;
		var medalIconPath:String = 'assets/medals/$medalId.png';

		if (Assets.exists(medalIconPath))
		{
			var bmpData:BitmapData = Assets.getBitmapData(medalIconPath);
			if (bmpData != null)
			{
				var bmp = new Bitmap(bmpData);
				bmp.smoothing = false;
				iconDisp = bmp;
			}
		}

		show(medalName, medalDescription, iconDisp);
	}

	public static function showBitmapData(medalName:String, medalDescription:String, ?bitmapData:BitmapData):Void
	{
		var iconDisp:DisplayObject = null;
		if (bitmapData != null)
		{
			var bmp = new Bitmap(bitmapData);
			bmp.smoothing = false;
			iconDisp = bmp;
		}
		show(medalName, medalDescription, iconDisp);
	}

	private static function pumpQueue():Void
	{
		if (activeToast != null || queue.length == 0)
			return;

		var next = queue.shift();
		var stage = FlxG.stage;
		if (stage == null)
			return;

		activeToast = new MedalToastOverlay(next.name, next.description, next.icon);
		stage.addChild(activeToast);
	}

	private function new(medalName:String, medalDescription:String, ?icon:DisplayObject)
	{
		super();

		mouseEnabled = false;
		mouseChildren = false;

		var fontName:String = "Arial";
		var embedFont:Bool = false;
		if (Assets.exists(FONT_PATH))
		{
			var f = Assets.getFont(FONT_PATH);
			if (f != null && f.fontName != null)
			{
				fontName = f.fontName;
				embedFont = true;
			}
		}

		var textLeft:Float = 10 + ICON_SIZE + 10;
		var textWidth:Float = PANEL_WIDTH - textLeft - 10;

		var titleFormat = new TextFormat(fontName, 14, 0xFFFF00, true);
		var titleField = new TextField();
		titleField.embedFonts = embedFont;
		titleField.defaultTextFormat = titleFormat;
		titleField.selectable = false;
		titleField.mouseEnabled = false;
		titleField.wordWrap = true;
		titleField.autoSize = TextFieldAutoSize.LEFT;
		titleField.x = textLeft;
		titleField.y = 7;
		titleField.width = textWidth;
		#if NEWGROUNDS_ON
		titleField.text = 'MEDAL: $medalName';
		#else
		titleField.text = 'ACHIEVEMENT: $medalName';
		#end
		addChild(titleField);

		var descY:Float = titleField.y + titleField.textHeight + 4;

		var descFormat = new TextFormat(fontName, 12, 0xFFFFFF, false);
		var descField = new TextField();
		descField.embedFonts = embedFont;
		descField.defaultTextFormat = descFormat;
		descField.selectable = false;
		descField.mouseEnabled = false;
		descField.wordWrap = true;
		descField.autoSize = TextFieldAutoSize.LEFT;
		descField.x = textLeft;
		descField.y = descY;
		descField.width = textWidth;
		descField.text = medalDescription;
		addChild(descField);

		var contentBottom:Float = descField.y + descField.textHeight + 10;
		var iconBottom:Float = 11 + ICON_SIZE + 11;
		panelHeight = Math.max(MIN_PANEL_HEIGHT, Math.max(contentBottom, iconBottom));

		graphics.clear();
		graphics.beginFill(0x141414, 0.95);
		graphics.lineStyle(2, 0xFFD700, 1);
		graphics.drawRect(0, 0, PANEL_WIDTH, panelHeight);
		graphics.endFill();

		var iconHolder = new Sprite();
		iconHolder.mouseEnabled = false;
		iconHolder.mouseChildren = false;
		iconHolder.x = 10;
		iconHolder.y = (panelHeight - ICON_SIZE) * 0.5;

		iconHolder.graphics.beginFill(0x262626, 1);
		iconHolder.graphics.lineStyle(1, 0xFFD700, 0.8);
		iconHolder.graphics.drawRect(0, 0, ICON_SIZE, ICON_SIZE);
		iconHolder.graphics.endFill();

		if (icon != null)
		{
			icon.width = ICON_SIZE - 4;
			icon.height = ICON_SIZE - 4;
			icon.x = 2;
			icon.y = 2;
			iconHolder.addChild(icon);
		}
		else
		{
			iconHolder.graphics.beginFill(0xFFD700, 1);
			iconHolder.graphics.drawCircle(ICON_SIZE * 0.5, ICON_SIZE * 0.5, 10);
			iconHolder.graphics.endFill();
		}

		addChild(iconHolder);

		syncGameViewport();
		x = offscreenX;
		y = targetY;

		addEventListener(Event.ENTER_FRAME, onEnterFrame);
	}

	private function syncGameViewport():Void
	{
		var game = FlxG.game;
		var gameScaleX:Float = (game != null && game.scaleX > 0) ? game.scaleX : 1.0;
		var gameScaleY:Float = (game != null && game.scaleY > 0) ? game.scaleY : 1.0;
		var gameOriginX:Float = (game != null) ? game.x : 0.0;
		var gameOriginY:Float = (game != null) ? game.y : 0.0;

		scaleX = gameScaleX;
		scaleY = gameScaleY;

		targetX = gameOriginX + (BASE_MARGIN_X * gameScaleX);
		targetY = gameOriginY + (BASE_MARGIN_Y * gameScaleY);
		offscreenX = gameOriginX - ((PANEL_WIDTH + BASE_MARGIN_X + 8) * gameScaleX);
	}

	private function onEnterFrame(e:Event):Void
	{
		syncGameViewport();

		var dt:Float = (FlxG.elapsed > 0) ? FlxG.elapsed : (1 / 30);
		phaseTime += dt;

		switch (phase)
		{
			case SLIDE_IN:
				var t:Float = Math.min(1, phaseTime / SLIDE_DURATION);
				var eased:Float = 1 - Math.pow(1 - t, 3);
				x = offscreenX + (targetX - offscreenX) * eased;
				if (t >= 1)
				{
					phase = HOLD;
					phaseTime = 0;
					x = targetX;
				}

			case HOLD:
				x = targetX;
				if (phaseTime >= HOLD_DURATION)
				{
					phase = SLIDE_OUT;
					phaseTime = 0;
				}

			case SLIDE_OUT:
				var tOut:Float = Math.min(1, phaseTime / SLIDE_DURATION);
				var easedOut:Float = tOut * tOut * tOut;
				x = targetX + (offscreenX - targetX) * easedOut;
				if (tOut >= 1)
				{
					destroySelf();
				}
		}
	}

	private function destroySelf():Void
	{
		removeEventListener(Event.ENTER_FRAME, onEnterFrame);
		if (parent != null)
		{
			parent.removeChild(this);
		}
		if (activeToast == this)
		{
			activeToast = null;
		}
		pumpQueue();
	}
}