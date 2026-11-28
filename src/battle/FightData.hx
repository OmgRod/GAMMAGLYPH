package battle;

typedef WeightedAttack = {
	var id:String;
	var weight:Float;
}

typedef BossConfig = {
	var id:String;
	var name:String;
	var maxHealth:Int;
	var defaultPlayerHealth:Int;
	var musicPath:String;
	var spriteScale:Float;
	var initialAttack:Null<String>;
	var extremeAttack:Null<String>;
	var attacks:Array<WeightedAttack>;
	var ?soulMode:String;
}