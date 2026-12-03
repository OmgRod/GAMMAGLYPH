package org.haxe.extension;

import android.os.Bundle;
import com.google.android.gms.games.PlayGames;
import com.google.android.gms.games.PlayGamesSdk;

public class Google_play_games extends Extension {
	private static final int RC_ACHIEVEMENT_UI = 9001;
	private static volatile boolean sSignedIn = false;

	@Override
	public void onCreate(Bundle savedInstanceState) {
		super.onCreate(savedInstanceState);
		PlayGamesSdk.initialize(mainActivity);
		refreshAuthState();
	}

	@Override
	public void onResume() {
		super.onResume();
		refreshAuthState();
	}

	private static void refreshAuthState() {
		if (mainActivity == null) return;
		PlayGames.getGamesSignInClient(mainActivity)
			.isAuthenticated()
			.addOnCompleteListener(task -> {
				sSignedIn = task.isSuccessful() && task.getResult().isAuthenticated();
			});
	}

	public static void init() {
		if (mainActivity == null) return;
		mainActivity.runOnUiThread(() -> {
			PlayGamesSdk.initialize(mainActivity);
			refreshAuthState();
		});
	}

	public static void signIn() {
		if (mainActivity == null) return;
		mainActivity.runOnUiThread(() -> {
			PlayGames.getGamesSignInClient(mainActivity)
				.signIn()
				.addOnCompleteListener(task -> {
					sSignedIn = task.isSuccessful() && task.getResult().isAuthenticated();
				});
		});
	}

	public static boolean isSignedIn() {
		return sSignedIn;
	}

	public static void unlockAchievement(String achievementId) {
		if (mainActivity == null || achievementId == null || achievementId.isEmpty()) return;
		mainActivity.runOnUiThread(() -> {
			PlayGames.getAchievementsClient(mainActivity).unlock(achievementId);
		});
	}

	public static void incrementAchievement(String achievementId, int steps) {
		if (mainActivity == null || achievementId == null || achievementId.isEmpty() || steps <= 0) return;
		mainActivity.runOnUiThread(() -> {
			PlayGames.getAchievementsClient(mainActivity).increment(achievementId, steps);
		});
	}

	public static void showAchievements() {
		if (mainActivity == null) return;
		mainActivity.runOnUiThread(() -> {
			PlayGames.getAchievementsClient(mainActivity)
				.getAchievementsIntent()
				.addOnSuccessListener(intent -> {
					mainActivity.startActivityForResult(intent, RC_ACHIEVEMENT_UI);
				});
		});
	}
}
