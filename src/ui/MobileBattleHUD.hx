package ui;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.math.FlxMath;
import flixel.math.FlxPoint;
import flixel.util.FlxColor;

class MobileBattleHUD extends FlxGroup
{
	private static inline var JOY_BASE_R:Float  = 54;
	private static inline var JOY_KNOB_MAX:Float = 40;
	private static inline var BTN_R:Float        = 38;
	private static inline var MARGIN_B:Float     = 28;
	private static inline var MARGIN_X:Float     = 70;

	private var joyCX:Float;
	private var joyCY:Float;
	private var btnCX:Float;
	private var btnCY:Float;

	private var joyBase:FlxSprite;
	private var joyKnob:FlxSprite;
	private var shootBtn:FlxSprite;
	private var shootBtnRing:FlxSprite;

	private var joyTouchId:Int = -1;
	private var btnTouchId:Int = -1;

	public var moveX:Float = 0;
	public var moveY:Float = 0;
	public var shootJustPressed:Bool  = false;
	public var shootPressed:Bool      = false;
	public var shootJustReleased:Bool = false;

	public var showShootButton:Bool = true;

	public function new()
	{
		super();

		joyCX = FlxG.width  - MARGIN_X;
		joyCY = FlxG.height - MARGIN_B - JOY_BASE_R;
		btnCX = MARGIN_X;
		btnCY = FlxG.height - MARGIN_B - BTN_R;

		joyBase = makeCircle(Std.int(JOY_BASE_R * 2), 0xCC333355, 0xBB8888FF, 3);
		centreSprite(joyBase, joyCX, joyCY);
		joyBase.scrollFactor.set(0, 0);
		add(joyBase);

		joyKnob = makeCircle(28, 0xFFAAAAEE, 0xFFFFFFFF, 2);
		centreSprite(joyKnob, joyCX, joyCY);
		joyKnob.scrollFactor.set(0, 0);
		add(joyKnob);

		shootBtnRing = makeCircle(Std.int(BTN_R * 2), 0xCC554400, 0xBBFFCC00, 3);
		centreSprite(shootBtnRing, btnCX, btnCY);
		shootBtnRing.scrollFactor.set(0, 0);
		add(shootBtnRing);

		shootBtn = makeCircle(Std.int(BTN_R * 1.3), 0xFFFFBB00, 0x00000000, 0);
		centreSprite(shootBtn, btnCX, btnCY);
		shootBtn.scrollFactor.set(0, 0);
		add(shootBtn);

		#if !FLX_TOUCH
		setVisible(false);
		#end
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		shootJustPressed  = false;
		shootJustReleased = false;

		#if FLX_TOUCH
		_processTouches();
		#end
	}

	#if FLX_TOUCH
	private function _processTouches():Void
	{
		var prevBtnHeld:Bool = shootPressed;

		var joyStillActive:Bool = false;
		var btnStillActive:Bool = false;

		for (touch in FlxG.touches.list)
		{
			var tx:Float = touch.viewX;
			var ty:Float = touch.viewY;

			if (joyTouchId == touch.touchPointID)
			{
				joyStillActive = true;
				var dx:Float = tx - joyCX;
				var dy:Float = ty - joyCY;
				var dist:Float = Math.sqrt(dx * dx + dy * dy);
				if (dist > JOY_KNOB_MAX)
				{
					dx = (dx / dist) * JOY_KNOB_MAX;
					dy = (dy / dist) * JOY_KNOB_MAX;
				}
				moveX = dx / JOY_KNOB_MAX;
				moveY = dy / JOY_KNOB_MAX;
				centreSprite(joyKnob, joyCX + dx, joyCY + dy);
			}
			else if (joyTouchId == -1 && touch.justPressed)
			{
				var dx:Float = tx - joyCX;
				var dy:Float = ty - joyCY;
				if (Math.sqrt(dx * dx + dy * dy) <= JOY_BASE_R * 1.3)
				{
					joyTouchId = touch.touchPointID;
					joyStillActive = true;
					moveX = 0; moveY = 0;
					centreSprite(joyKnob, joyCX, joyCY);
				}
			}

			if (!showShootButton) continue;

			if (btnTouchId == touch.touchPointID)
			{
				btnStillActive = true;
			}
			else if (btnTouchId == -1 && touch.justPressed)
			{
				var dx:Float = tx - btnCX;
				var dy:Float = ty - btnCY;
				if (Math.sqrt(dx * dx + dy * dy) <= BTN_R * 1.4)
				{
					btnTouchId = touch.touchPointID;
					btnStillActive = true;
				}
			}
		}

		if (!joyStillActive && joyTouchId != -1)
		{
			joyTouchId = -1;
			moveX = 0;
			moveY = 0;
			centreSprite(joyKnob, joyCX, joyCY);
		}

		if (!btnStillActive && btnTouchId != -1)
		{
			btnTouchId    = -1;
			shootPressed  = false;
			shootJustReleased = true;
		}
		else if (btnStillActive && !prevBtnHeld)
		{
			shootPressed     = true;
			shootJustPressed = true;
		}
		else
		{
			shootPressed = btnStillActive;
		}

		if (showShootButton)
		{
			shootBtn.alpha      = shootPressed ? 1.0 : 0.65;
			shootBtnRing.alpha  = showShootButton ? (shootPressed ? 1.0 : 0.6) : 0.0;
		}
		else
		{
			shootBtn.alpha     = 0.0;
			shootBtnRing.alpha = 0.0;
		}
	}
	#end

	public function setVisible(v:Bool):Void
	{
		for (m in members)
		{
			if (m != null) cast(m, flixel.FlxBasic).visible = v;
		}
	}

	private static function makeCircle(diameter:Int, fill:FlxColor, border:FlxColor, borderW:Int):FlxSprite
	{
		var s = new FlxSprite();
		s.makeGraphic(diameter, diameter, 0x00000000, true);
		var r:Int = Std.int(diameter / 2);
		var bmpData = s.pixels;
		for (py in 0...diameter)
		{
			for (px in 0...diameter)
			{
				var dx:Int = px - r;
				var dy:Int = py - r;
				var d:Float = Math.sqrt(dx * dx + dy * dy);
				if (d <= r - borderW)
				{
					bmpData.setPixel32(px, py, fill);
				}
				else if (d <= r && borderW > 0)
				{
					bmpData.setPixel32(px, py, border);
				}
			}
		}
		s.dirty = true;
		return s;
	}

	private static inline function centreSprite(s:FlxSprite, cx:Float, cy:Float):Void
	{
		s.x = cx - s.width  * 0.5;
		s.y = cy - s.height * 0.5;
	}
}
