package rooms;

import rooms.ParallaxBossRoom.ParallaxLayerConfig;
import rooms.ParallaxBossRoom.ParallaxRoomConfig;

class KnightRoom extends ParallaxBossRoom
{
	public static function defaultConfig():ParallaxRoomConfig
	{
		return {
			bossId: "knight",
			npcGraphicPath: "assets/costumes/enemies/map/knight.png",
			npcBaseX: 400,
			npcBaseY: 120,
			npcScaleMultiplier: 1.0,
			layers: defaultLayers()
		};
	}

	public static function defaultLayers():Array<ParallaxLayerConfig>
	{
		return [
			{
				path: "assets/costumes/map/tenna/bg_far.png",
				scrollX: 0.2,
				scrollY: 0.2,
				autoScrollX: -12,
				autoScrollY: 0,
				alpha: 1.0,
				tileX: true,
				tileY: false
			},
			{
				path: "assets/costumes/map/tenna/bg_mid.png",
				scrollX: 0.5,
				scrollY: 0.5,
				autoScrollX: -24,
				autoScrollY: 0,
				alpha: 0.9,
				tileX: true,
				tileY: false
			},
			{
				path: "assets/costumes/map/tenna/bg_near.png",
				scrollX: 0.85,
				scrollY: 0.85,
				autoScrollX: 0,
				autoScrollY: 0,
				alpha: 1.0,
				tileX: true,
				tileY: false
			}
		];
	}

	public function new(?customConfig:ParallaxRoomConfig)
	{
		super(customConfig != null ? customConfig : defaultConfig());
	}
}
