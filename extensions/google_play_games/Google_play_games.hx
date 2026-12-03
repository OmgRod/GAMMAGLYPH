package;

#if (android && GOOGLE_PLAY_GAMES)
import lime.system.JNI;
#end

class Google_play_games
{
	public static function init():Void
	{
		#if (android && GOOGLE_PLAY_GAMES)
		init_jni();
		#end
	}

	public static function signIn():Void
	{
		#if (android && GOOGLE_PLAY_GAMES)
		signIn_jni();
		#end
	}

	public static function isSignedIn():Bool
	{
		#if (android && GOOGLE_PLAY_GAMES)
		return isSignedIn_jni();
		#else
		return false;
		#end
	}

	public static function unlockAchievement(achievementId:String):Void
	{
		#if (android && GOOGLE_PLAY_GAMES)
		unlockAchievement_jni(achievementId);
		#end
	}

	public static function incrementAchievement(achievementId:String, steps:Int):Void
	{
		#if (android && GOOGLE_PLAY_GAMES)
		incrementAchievement_jni(achievementId, steps);
		#end
	}

	public static function showAchievements():Void
	{
		#if (android && GOOGLE_PLAY_GAMES)
		showAchievements_jni();
		#end
	}

	#if (android && GOOGLE_PLAY_GAMES)
	private static var init_jni = JNI.createStaticMethod("org.haxe.extension.Google_play_games", "init", "()V");
	private static var signIn_jni = JNI.createStaticMethod("org.haxe.extension.Google_play_games", "signIn", "()V");
	private static var isSignedIn_jni = JNI.createStaticMethod("org.haxe.extension.Google_play_games", "isSignedIn", "()Z");
	private static var unlockAchievement_jni = JNI.createStaticMethod("org.haxe.extension.Google_play_games", "unlockAchievement", "(Ljava/lang/String;)V");
	private static var incrementAchievement_jni = JNI.createStaticMethod("org.haxe.extension.Google_play_games", "incrementAchievement", "(Ljava/lang/String;I)V");
	private static var showAchievements_jni = JNI.createStaticMethod("org.haxe.extension.Google_play_games", "showAchievements", "()V");
	#end
}
