package rooms;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.FlxBackdrop;
import flixel.util.FlxAxes;
import openfl.utils.Assets;
import states.WalkingState;

typedef ParallaxLayerConfig =
{
	var path:String;
	var ?scrollX:Float;
	var ?scrollY:Float;
	var ?autoScrollX:Float;
	var ?autoScrollY:Float;
	var ?offsetX:Float;
	var ?offsetY:Float;
	var ?alpha:Float;
	var ?tileX:Bool;
	var ?tileY:Bool;
}

typedef ParallaxRoomConfig =
{
	var bossId:String;
	var npcGraphicPath:String;
	var ?npcBaseX:Float;
	var ?npcBaseY:Float;
	var ?npcScaleMultiplier:Float;
	var layers:Array<ParallaxLayerConfig>;
}

private typedef ActiveParallaxLayer =
{
	var sprite:FlxSprite;
	var config:ParallaxLayerConfig;
	var autoOffsetX:Float;
	var autoOffsetY:Float;
}

class ParallaxBossRoom extends BaseRoom
{
	private var roomConfig:ParallaxRoomConfig;
	private var activeLayers:Array<ActiveParallaxLayer> = [];
	private var cutsceneStarted:Bool = false;

	public function new(config:ParallaxRoomConfig)
	{
		super();
		this.roomConfig = config;
	}

	override public function onEnter(state:WalkingState):Void
	{
		cutsceneStarted = false;

		setupParallaxLayers(state);
		state.syncRoomPositions();

		var baseX:Float = roomConfig.npcBaseX != null ? roomConfig.npcBaseX : 400;
		var baseY:Float = roomConfig.npcBaseY != null ? roomConfig.npcBaseY : 120;
		var scaleMult:Float = roomConfig.npcScaleMultiplier != null ? roomConfig.npcScaleMultiplier : 1.0;

		setupNpc(state, roomConfig.npcGraphicPath, baseX, baseY);
		if (npcSprite != null)
		{
			npcSprite.scale.set(state.roomScale * scaleMult, state.roomScale * scaleMult);
			npcSprite.updateHitbox();
			npcSprite.alpha = 0.0;
			npcSprite.visible = true;
		}
	}

	private function setupParallaxLayers(state:WalkingState):Void
	{
		clearParallaxLayers(state);

		if (roomConfig.layers == null)
			return;

		for (layerCfg in roomConfig.layers)
		{
			var sprite:FlxSprite;
			var tileX:Bool = layerCfg.tileX == true;
			var tileY:Bool = layerCfg.tileY == true;

			if (tileX || tileY)
			{
				var axes:FlxAxes = (tileX && tileY) ? FlxAxes.XY : (tileX ? FlxAxes.X : FlxAxes.Y);
				var backdrop = new FlxBackdrop(null, axes);
				if (layerCfg.path != null && Assets.exists(layerCfg.path))
				{
					backdrop.loadGraphic(layerCfg.path);
				}
				else
				{
					backdrop.makeGraphic(FlxG.width, FlxG.height, 0x00000000);
				}
				sprite = backdrop;
			}
			else
			{
				sprite = new FlxSprite();
				if (layerCfg.path != null && Assets.exists(layerCfg.path))
				{
					sprite.loadGraphic(layerCfg.path);
				}
				else
				{
					sprite.makeGraphic(FlxG.width, FlxG.height, 0x00000000);
				}
			}

			sprite.alpha = layerCfg.alpha != null ? layerCfg.alpha : 1.0;
			state.insert(0, sprite);

			activeLayers.push({
				sprite: sprite,
				config: layerCfg,
				autoOffsetX: 0,
				autoOffsetY: 0
			});
		}
	}

	private function clearParallaxLayers(state:WalkingState):Void
	{
		for (layer in activeLayers)
		{
			if (layer.sprite != null)
			{
				state.remove(layer.sprite, true);
				layer.sprite.destroy();
			}
		}
		activeLayers = [];
	}

	override public function onUpdate(state:WalkingState, elapsed:Float):Void
	{
		for (layer in activeLayers)
		{
			if (layer.config.autoScrollX != null)
				layer.autoOffsetX += layer.config.autoScrollX * elapsed;
			if (layer.config.autoScrollY != null)
				layer.autoOffsetY += layer.config.autoScrollY * elapsed;
		}
	}

	override public function onSync(state:WalkingState, roomBgX:Float, roomBgY:Float, roomScale:Float):Void
	{
		super.onSync(state, roomBgX, roomBgY, roomScale);

		for (layer in activeLayers)
		{
			if (layer.sprite == null)
				continue;

			var sx:Float = layer.config.scrollX != null ? layer.config.scrollX : 1.0;
			var sy:Float = layer.config.scrollY != null ? layer.config.scrollY : 1.0;
			var ox:Float = layer.config.offsetX != null ? layer.config.offsetX : 0.0;
			var oy:Float = layer.config.offsetY != null ? layer.config.offsetY : 0.0;

			layer.sprite.x = (roomBgX * sx) + (ox * roomScale) + layer.autoOffsetX;
			layer.sprite.y = (roomBgY * sy) + (oy * roomScale) + layer.autoOffsetY;
		}
	}

	override public function onScale(state:WalkingState, roomScale:Float):Void
	{
		var scaleMult:Float = roomConfig.npcScaleMultiplier != null ? roomConfig.npcScaleMultiplier : 1.0;
		if (npcSprite != null)
		{
			npcSprite.scale.set(roomScale * scaleMult, roomScale * scaleMult);
			npcSprite.updateHitbox();
		}

		for (layer in activeLayers)
		{
			if (layer.sprite != null)
			{
				layer.sprite.scale.set(roomScale, roomScale);
				layer.sprite.updateHitbox();
			}
		}
	}

	override public function onExit(state:WalkingState):Void
	{
		cutsceneStarted = false;
		clearParallaxLayers(state);
		super.onExit(state);
	}

	public function triggerCutscene(state:WalkingState):Void
	{
		if (cutsceneStarted)
			return;

		cutsceneStarted = true;
		startBattle(state, roomConfig.bossId);
	}
}
