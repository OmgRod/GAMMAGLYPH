package utils;

import ui.MedalToastOverlay;

typedef AchievementDef =
{
	var id:String;
	var medalId:Int;
	@:optional var googlePlayId:String;
	var name:String;
	var description:String;
}

class AchievementHelper
{
	public static final ACHIEVEMENTS:Map<String, AchievementDef> = [
		"dog" => {
			id: "dog",
			medalId: 91216,
			name: "achievement.dog.name",
			description: "achievement.dog.desc"
		},
		"king" => {
			id: "king",
			medalId: 91217,
			name: "achievement.king.name",
			description: "achievement.king.desc"
		},
		"jevil" => {
			id: "jevil",
			medalId: 91218,
			name: "achievement.jevil.name",
			description: "achievement.jevil.desc"
		},
		"queen" => {
			id: "queen",
			medalId: 91291,
			name: "achievement.queen.name",
			description: "achievement.queen.desc"
		},
		"flowery" => {
			id: "flowery",
			medalId: 94777,
			name: "achievement.flowery.name",
			description: "achievement.flowery.desc"
		},
		"gerson" => {
			id: "gerson",
			medalId: 94778,
			name: "achievement.gerson.name",
			description: "achievement.gerson.desc"
		},
		"jackenstein" => {
			id: "jackenstein",
			medalId: 94779,
			name: "achievement.jackenstein.name",
			description: "achievement.jackenstein.desc"
		},
		"knight" => {
			id: "knight",
			medalId: 94780,
			name: "achievement.knight.name",
			description: "achievement.knight.desc"
		},
		"tenna" => {
			id: "tenna",
			medalId: 94781,
			name: "achievement.tenna.name",
			description: "achievement.tenna.desc"
		},
		"pink" => {
			id: "pink",
			medalId: 94782,
			name: "achievement.pink.name",
			description: "achievement.pink.desc"
		},
		"spamton" => {
			id: "spamton",
			medalId: 94783,
			name: "achievement.spamton.name",
			description: "achievement.spamton.desc"
		},
		"hitbox" => {
			id: "hitbox",
			medalId: 94824,
			name: "achievement.hitbox.name",
			description: "achievement.hitbox.desc"
		}
	];

	public static function get(id:String):Null<AchievementDef>
	{
		if (id == null)
			return null;
		return ACHIEVEMENTS.get(id.toLowerCase());
	}

	public static function getByMedalId(medalId:Int):Null<AchievementDef>
	{
		for (def in ACHIEVEMENTS)
		{
			if (def.medalId == medalId)
				return def;
		}
		return null;
	}

	public static function unlock(id:String):Void
	{
		if (id == null)
			return;
		var key = id.toLowerCase();
		var def = ACHIEVEMENTS.get(key);
		if (def == null)
			return;

		var newlyUnlocked = GameData.unlockAchievement(key);
		if (newlyUnlocked)
		{
			MedalToastOverlay.showAchievement(def.id, def.name, def.description);
			trace('[Achievement] Unlocked $key: ${def.name}');
		}

		#if NEWGROUNDS_ON
		if (def.medalId > 0)
			NewgroundsHelper.unlockMedal(def.medalId, false);
		#end

		#if (android && GOOGLE_PLAY_GAMES)
		if (def.googlePlayId != null && def.googlePlayId.length > 0)
			Google_play_games.unlockAchievement(def.googlePlayId);
		#end
	}
}
