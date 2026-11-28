package rooms;

import flixel.FlxG;
import flixel.FlxSprite;
import openfl.utils.Assets;
import battle.FightRegistry;
import states.BattleState;
import states.WalkingState;
import utils.GameData;

class BaseRoom implements RoomController
{
	public var npcSprite:FlxSprite;
	public var npcBaseX:Float = 0;
	public var npcBaseY:Float = 0;
	public var npcOffsetX:Float = 0;
	public var npcOffsetY:Float = 0;

	public function new() {}

	public function onEnter(state:WalkingState):Void {}

	public function onUpdate(state:WalkingState, elapsed:Float):Void {}

	public function onSync(state:WalkingState, roomBgX:Float, roomBgY:Float, roomScale:Float):Void
	{
		if (npcSprite != null)
		{
			npcSprite.x = roomBgX + (npcBaseX * roomScale) + npcOffsetX;
			npcSprite.y = roomBgY + (npcBaseY * roomScale) + npcOffsetY;
		}
	}

	public function onScale(state:WalkingState, roomScale:Float):Void
	{
		if (npcSprite != null)
		{
			npcSprite.scale.set(roomScale, roomScale);
			npcSprite.updateHitbox();
		}
	}

	public function onExit(state:WalkingState):Void
	{
		if (npcSprite != null)
		{
			state.remove(npcSprite, true);
			npcSprite.destroy();
			npcSprite = null;
		}
	}

	public function setupNpc(state:WalkingState, graphicPath:String, baseX:Float, baseY:Float, aboveHitboxes:Bool = true):FlxSprite
	{
		npcBaseX = baseX;
		npcBaseY = baseY;
		npcOffsetX = 0;
		npcOffsetY = 0;

		npcSprite = new FlxSprite();
		if (graphicPath != null && Assets.exists(graphicPath))
		{
			npcSprite.loadGraphic(graphicPath);
		}
		else
		{
			npcSprite.makeGraphic(48, 48, 0x00000000);
		}
		npcSprite.alpha = 0.0;
		npcSprite.visible = true;

		if (aboveHitboxes)
		{
			state.insertAboveHitboxes(npcSprite);
		}
		else
		{
			state.add(npcSprite);
		}
		return npcSprite;
	}

	public function startBattle(state:WalkingState, bossId:String):Void
	{
		var fight = FightRegistry.getController(bossId);
		var config = fight.getConfig();

		GameData.activeBoss = bossId;
		GameData.originalBossHealth = config.maxHealth;
		GameData.enemyHealth = config.maxHealth;
		if (config.soulMode != null && config.soulMode != "")
		{
			GameData.soulMode = config.soulMode;
		}

		if (GameData.playerHealth <= 0 || GameData.maxPlayerHealth <= 0)
		{
			GameData.playerHealth = config.defaultPlayerHealth;
			GameData.maxPlayerHealth = config.defaultPlayerHealth;
		}

		FlxG.save.data.playerHealth = GameData.playerHealth;
		FlxG.save.flush();
		state.stopRoomMusic();
		FlxG.switchState(() -> new BattleState(bossId));
	}
}
