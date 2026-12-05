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
			name: "It's a [[SECRET]]...",
			description: "You discovered the dog room."
		},
		"king" => {
			id: "king",
			medalId: 91217,
			name: "Royal Flush",
			description: "You defeated King"
		},
		"jevil" => {
			id: "jevil",
			medalId: 91218,
			name: "Chaos, Chaos!",
			description: "You defeated Jevil"
		},
		"queen" => {
			id: "queen",
			medalId: 91291,
			name: "Potassium Deficient No More",
			description: "You defeated Queen"
		},
		"flowery" => {
			id: "flowery",
			medalId: 94777,
			name: "All According to Plant",
			description: "You defeated Flowery"
		},
		"gerson" => {
			id: "gerson",
			medalId: 94778,
			name: "Gya ha ha!",
			description: "You defeated Old Man Gerson"
		},
		"jackenstein" => {
			id: "jackenstein",
			medalId: 94779,
			name: "Your Too Bright",
			description: "You defeated Jackenstein"
		},
		"knight" => {
			id: "knight",
			medalId: 94780,
			name: "Fountain Sealer",
			description: "You defeated The Roaring Knight"
		},
		"tenna" => {
			id: "tenna",
			medalId: 94781,
			name: "That's All Folks!",
			description: "You defeated Tenna"
		},
		"pink" => {
			id: "pink",
			medalId: 94782,
			name: "Cutie Revolution",
			description: "You defeated Pink"
		},
		"spamton" => {
			id: "spamton",
			medalId: 94783,
			name: "Now's Your Chance!",
			description: "You defeated Spamton NEO"
		},
		"hitbox" => {
			id: "hitbox",
			medalId: 94824,
			name: "[[HYPERLINK BLOCKED]]",
			description: "You walked into a wall and got sent back to spawn."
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
