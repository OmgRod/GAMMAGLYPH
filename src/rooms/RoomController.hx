package rooms;

import states.WalkingState;

interface RoomController
{
	public function onEnter(state:WalkingState):Void;
	public function onUpdate(state:WalkingState, elapsed:Float):Void;
	public function onSync(state:WalkingState, roomBgX:Float, roomBgY:Float, roomScale:Float):Void;
	public function onScale(state:WalkingState, roomScale:Float):Void;
	public function onExit(state:WalkingState):Void;
}