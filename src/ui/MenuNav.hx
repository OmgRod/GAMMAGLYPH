package ui;

import flixel.FlxG;
import flixel.input.gamepad.FlxGamepad;

class MenuNav
{
	public var cols:Int = 1;

	public var focusIndex(default, null):Int = 0;

	public var active:Bool = false;

	private var _items:Array<NavItem> = [];
	private var _backCallback:Null<Void->Void>;

	private static inline var REPEAT_DELAY:Float = 0.4;
	private static inline var REPEAT_RATE:Float  = 0.12;

	private var _repeatTimer:Float = 0;
	private var _lastDir:Int = 0;

	private var _prevMouseX:Float = -9999;
	private var _prevMouseY:Float = -9999;

	private var _inputGuard:Float = 0.15;

	public function new(?backCallback:Void->Void)
	{
		_backCallback = backCallback;
	}

	public function addButton(btn:TextButton):MenuNav
	{
		_items.push({ kind: BTN, btn: btn, bossbtn: null, callback: null });
		return this;
	}

	public function addBossButton(btn:BossButton, onClick:Void->Void):MenuNav
	{
		_items.push({ kind: BOSS, btn: null, bossbtn: btn, callback: onClick });
		return this;
	}

	public function setFocus(index:Int):Void
	{
		focusIndex = clamp(index, 0, _items.length - 1);
		active = true;
		_warpCursorToFocus();
	}

	public function update(elapsed:Float):Void
	{
		if (DialogueBox.closedTicks == FlxG.game.ticks)
			return;
		if (_items.length == 0)
			return;

		if (_inputGuard > 0)
		{
			_inputGuard -= elapsed;
		}

		var mx:Float = FlxG.mouse.x;
		var my:Float = FlxG.mouse.y;
		if (_prevMouseX == -9999)
		{
			_prevMouseX = mx;
			_prevMouseY = my;
		}
		var mouseMoved:Bool = (mx != _prevMouseX || my != _prevMouseY);
		_prevMouseX = mx;
		_prevMouseY = my;

		if (mouseMoved)
		{
			active = false;
			utils.Cursor.navActive = false;
		}

		var pad:FlxGamepad = FlxG.gamepads.lastActive;

		var anyPadInput:Bool = (pad != null) && (
			pad.pressed.DPAD_UP    || pad.pressed.DPAD_DOWN  ||
			pad.pressed.DPAD_LEFT  || pad.pressed.DPAD_RIGHT ||
			pad.analog.value.LEFT_STICK_X < -0.4 ||
			pad.analog.value.LEFT_STICK_X >  0.4 ||
			pad.analog.value.LEFT_STICK_Y < -0.4 ||
			pad.analog.value.LEFT_STICK_Y >  0.4 ||
			pad.justPressed.A || pad.justPressed.B || pad.justPressed.START
		);
		var anyKeyNav:Bool =
			FlxG.keys.justPressed.UP    || FlxG.keys.justPressed.DOWN  ||
			FlxG.keys.justPressed.LEFT  || FlxG.keys.justPressed.RIGHT ||
			FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.Z     ||
			FlxG.keys.justPressed.BACKSPACE || FlxG.keys.justPressed.ESCAPE;

		if (anyPadInput || anyKeyNav)
		{
			if (!active)
			{
				active = true;
				_warpCursorToFocus();
			}
		}

		if (!active)
			return;

		utils.Cursor.navActive = true;
		_warpCursorToFocus();

		var rows:Int = Math.ceil(_items.length / cols);

		var dirH:Int = 0;
		var dirV:Int = 0;

		if (pad != null)
		{
			if (pad.justPressed.DPAD_LEFT  || pad.analog.value.LEFT_STICK_X < -0.4) dirH = -1;
			if (pad.justPressed.DPAD_RIGHT || pad.analog.value.LEFT_STICK_X >  0.4) dirH =  1;
			if (pad.justPressed.DPAD_UP    || pad.analog.value.LEFT_STICK_Y < -0.4) dirV = -1;
			if (pad.justPressed.DPAD_DOWN  || pad.analog.value.LEFT_STICK_Y >  0.4) dirV =  1;
		}
		if (FlxG.keys.justPressed.LEFT)  dirH = -1;
		if (FlxG.keys.justPressed.RIGHT) dirH =  1;
		if (FlxG.keys.justPressed.UP)    dirV = -1;
		if (FlxG.keys.justPressed.DOWN)  dirV =  1;

		if (cols == 1)
		{
			if (dirH != 0 && dirV == 0) dirV = dirH;
			dirH = 0;
		}

		var delta:Int = dirV + (cols > 1 ? dirH : 0);

		var holdDir:Int = 0;
		if (pad != null)
		{
			if (pad.pressed.DPAD_UP    || pad.analog.value.LEFT_STICK_Y < -0.4) holdDir = -1;
			if (pad.pressed.DPAD_DOWN  || pad.analog.value.LEFT_STICK_Y >  0.4) holdDir =  1;
			if (cols > 1)
			{
				if (pad.pressed.DPAD_LEFT  || pad.analog.value.LEFT_STICK_X < -0.4) holdDir = -1;
				if (pad.pressed.DPAD_RIGHT || pad.analog.value.LEFT_STICK_X >  0.4) holdDir =  1;
			}
		}
		if (FlxG.keys.pressed.UP)    holdDir = -1;
		if (FlxG.keys.pressed.DOWN)  holdDir =  1;

		var holdDirH:Int = 0;
		var holdDirV:Int = 0;
		if (cols > 1 && pad != null)
		{
			if (pad.pressed.DPAD_LEFT  || pad.analog.value.LEFT_STICK_X < -0.4) holdDirH = -1;
			if (pad.pressed.DPAD_RIGHT || pad.analog.value.LEFT_STICK_X >  0.4) holdDirH =  1;
			if (pad.pressed.DPAD_UP    || pad.analog.value.LEFT_STICK_Y < -0.4) holdDirV = -1;
			if (pad.pressed.DPAD_DOWN  || pad.analog.value.LEFT_STICK_Y >  0.4) holdDirV =  1;
		}

		if (delta != 0)
		{
			_move(dirH, dirV);
			_lastDir   = delta;
			_repeatTimer = REPEAT_DELAY;
		}
		else if (holdDir != 0 || holdDirH != 0 || holdDirV != 0)
		{
			_repeatTimer -= elapsed;
			if (_repeatTimer <= 0)
			{
				_repeatTimer = REPEAT_RATE;
				if (cols == 1)
					_move(0, holdDir);
				else
					_move(holdDirH, holdDirV);
			}
		}
		else
		{
			_lastDir     = 0;
			_repeatTimer = 0;
		}

		var confirmJust:Bool = FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.Z;
		if (pad != null && pad.justPressed.A) confirmJust = true;

		if (confirmJust && _inputGuard <= 0)
		{
			_triggerFocus();
		}

		var backJust:Bool = FlxG.keys.justPressed.BACKSPACE || FlxG.keys.justPressed.ESCAPE;
		if (pad != null && pad.justPressed.B) backJust = true;

		if (backJust && _inputGuard <= 0 && _backCallback != null)
		{
			UIHelper.playSelect();
			_backCallback();
		}
	}

	private function _move(dh:Int, dv:Int):Void
	{
		if (_items.length == 0) return;

		var col:Int  = focusIndex % cols;
		var row:Int  = Std.int(focusIndex / cols);
		var rows:Int = Math.ceil(_items.length / cols);

		col  = (col  + dh + cols) % cols;
		row  = (row  + dv + rows) % rows;

		var next:Int = row * cols + col;
		if (next >= _items.length) next = _items.length - 1;

		if (next != focusIndex)
		{
			focusIndex = next;
			FlxG.sound.play("assets/sounds/click.ogg", 0.4);
			_warpCursorToFocus();
		}
	}

	private function _triggerFocus():Void
	{
		if (_items.length == 0) return;
		var item = _items[focusIndex];
		switch (item.kind)
		{
			case BTN:
				if (item.btn != null && item.btn.enabled && item.btn.onClick != null)
					item.btn.onClick();
			case BOSS:
				if (item.callback != null)
					item.callback();
		}
	}

	private function _warpCursorToFocus():Void
	{
		if (_items.length == 0) return;
		var item = _items[focusIndex];
		var cx:Float = 0;
		var cy:Float = 0;
		switch (item.kind)
		{
			case BTN:
				if (item.btn == null) return;
				cx = item.btn.x + item.btn.width  * 0.5;
				cy = item.btn.y + item.btn.height * 0.5;
			case BOSS:
				if (item.bossbtn == null) return;
				cx = item.bossbtn.getCenterX();
				cy = item.bossbtn.getCenterY();
		}
		utils.Cursor.warpTo(cx, cy);
	}

	private static inline function clamp(v:Int, lo:Int, hi:Int):Int
	{
		return v < lo ? lo : (v > hi ? hi : v);
	}

	public function destroy():Void
	{
		utils.Cursor.navActive = false;
		_items = [];
	}
}

private enum NavKind { BTN; BOSS; }

private typedef NavItem =
{
	kind:NavKind,
	btn:Null<TextButton>,
	bossbtn:Null<BossButton>,
	callback:Null<Void->Void>
}
