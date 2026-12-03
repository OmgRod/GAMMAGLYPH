package states;

import flixel.FlxBasic;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.util.FlxColor;
import openfl.utils.Assets;
import objects.Kris;
import rooms.DogRoom;
import rooms.PreKingRoom;
import rooms.JevilRoom;
import rooms.QueenRoom;
import rooms.SpamtonRoom;
import rooms.TennaRoom;
import rooms.KnightRoom;
import rooms.RoomController;
import ui.DialogueBox;
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import openfl.system.System;
import utils.AchievementHelper;
import utils.DebugSettings;
import utils.Cursor;

typedef SpecialHitboxConfig =
{
	var id:String;
	var imagePath:String;
	var onTrigger:Void->Void;
	var ?continuous:Bool;
}

typedef SpecialHitboxInstance =
{
	var config:SpecialHitboxConfig;
	var sprite:FlxSprite;
	var wasTouching:Bool;
}

typedef RoomConfig =
{
	var id:String;
	var worldType:String;
	var bgPath:String;
	var hitboxPath:String;
	var musicPath:String;
	var spawnX:Float;
	var spawnY:Float;
	var roomScale:Float;
	var specialHitboxes:Array<SpecialHitboxConfig>;
	var ?controller:RoomController;
}

class WalkingState extends FlxState
{
	public static var canWalk:Bool = false;

	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";
	private static inline var WALK_SPEED:Float = 150;
	private static inline var TOUCH_DEADZONE:Float = 12;
	private static inline var HITBOX_ALPHA:Float = 0.45;

	public var currentRoomId:String;
	public var kris:Kris;
	public var dialogueBox:DialogueBox;

	private var rooms:Array<RoomConfig>;
	private var activeRoom:RoomConfig;
	private var activeController:RoomController;
	public var roomScale:Float = 1.0;

	public var playerX:Float = 0;
	public var playerY:Float = 0;

	private var roomBg:FlxSprite;
	private var roomHitboxes:FlxSprite;
	private var specialHitboxInstances:Array<SpecialHitboxInstance> = [];
	private var pauseBtn:FlxSprite;

	private var debugVisible:Bool = true;
	private var debugGroup:FlxGroup;
	private var debugText:FlxText;
	private var copyFeedbackTimer:Float = 0;

	public function new(?initialRoom:String = "pre-king")
	{
		super();
		this.currentRoomId = initialRoom;
		initRooms();
	}

	private function initRooms():Void
	{
		var dogRoomController = new DogRoom();
		var preKingController = new PreKingRoom();
		var jevilController = new JevilRoom();
		var queenController = new QueenRoom();
		var spamtonController = new SpamtonRoom();
		var tennaController = new TennaRoom();
		var knightController = new KnightRoom();

		rooms = [
			{
				id: "dog-room",
				worldType: "light",
				bgPath: "assets/costumes/map/dogRoom.png",
				hitboxPath: "assets/costumes/map/dogRoomHitboxes.png",
				musicPath: "assets/sounds/map/dogsong.ogg",
				spawnX: 305,
				spawnY: 421,
				roomScale: 1.0,
				controller: dogRoomController,
				specialHitboxes: [
					{
						id: "exit",
						imagePath: "assets/costumes/map/dogRoomExit.png",
						onTrigger: () -> DogRoom.onExitTrigger(this)
					}
				]
			},
			{
				id: "pre-king",
				worldType: "dark",
				bgPath: "assets/costumes/map/preKing.png",
				hitboxPath: "assets/costumes/map/preKingHitboxes.png",
				musicPath: "assets/sounds/map/castle.ogg",
				spawnX: 120,
				spawnY: 195,
				roomScale: 1.0,
				controller: preKingController,
				specialHitboxes: [
					{
						id: "dialog",
						imagePath: "assets/costumes/map/preKingTrigger.png",
						onTrigger: () -> preKingController.triggerCutscene(this)
					}
				]
			},
			{
				id: "jevil",
				worldType: "dark",
				bgPath: "assets/costumes/map/jevil.png",
				hitboxPath: "assets/costumes/map/jevilHitboxes.png",
				musicPath: "assets/sounds/map/circus.ogg",
				spawnX: 480,
				spawnY: 425,
				roomScale: 1.0,
				controller: jevilController,
				specialHitboxes: []
			},
			{
				id: "queen",
				worldType: "dark",
				bgPath: "assets/costumes/map/queen.png",
				hitboxPath: "assets/costumes/map/queenHitboxes.png",
				musicPath: "assets/sounds/map/palace.ogg",
				spawnX: 518,
				spawnY: 180,
				roomScale: 1.0,
				controller: queenController,
				specialHitboxes: [
					{
						id: "dialog",
						imagePath: "assets/costumes/map/queenTrigger.png",
						onTrigger: () -> queenController.triggerCutscene(this)
					}
				]
			},
			{
				id: "spamton",
				worldType: "dark",
				bgPath: "assets/costumes/map/spamton.png",
				hitboxPath: "assets/costumes/map/spamtonHitboxes.png",
				musicPath: "assets/sounds/map/roots.ogg",
				spawnX: 358,
				spawnY: 217,
				roomScale: 0.75,
				controller: spamtonController,
				specialHitboxes: [
					{
						id: "dialog",
						imagePath: "assets/costumes/map/spamtonTrigger.png",
						onTrigger: () -> spamtonController.triggerCutscene(this)
					}
				]
			},
			{
				id: "tenna",
				worldType: "dark",
				bgPath: "assets/costumes/map/tenna.png",
				hitboxPath: "assets/costumes/map/tennaHitboxes.png",
				musicPath: "assets/sounds/map/roots.ogg",
				spawnX: 100,
				spawnY: 190,
				roomScale: 0.75,
				controller: tennaController,
				specialHitboxes: [
					{
						id: "dialog",
						imagePath: "assets/costumes/map/tennaTrigger.png",
						onTrigger: () -> tennaController.triggerCutscene(this)
					}
				]
			},
			{
				id: "knight",
				worldType: "dark",
				bgPath: "assets/costumes/map/knight.png",
				hitboxPath: "assets/costumes/map/knightHitboxes.png",
				musicPath: "", // NO MUSIC!!!
				spawnX: 100,
				spawnY: 190,
				roomScale: 0.75,
				controller: knightController,
				specialHitboxes: [
					{
						id: "dialog",
						imagePath: "assets/costumes/map/knightTrigger.png",
						onTrigger: () -> knightController.triggerCutscene(this)
					}
				]
			}
		];
	}

	override public function create():Void
	{
		super.create();
		persistentUpdate = false;
		persistentDraw = true;

		DogRoom.checkDogUnlock();

		roomBg = new FlxSprite();
		add(roomBg);

		roomHitboxes = new FlxSprite();
		roomHitboxes.alpha = 0.0;
		add(roomHitboxes);

		kris = new Kris();
		add(kris);

		dialogueBox = new DialogueBox();
		add(dialogueBox);

		pauseBtn = new FlxSprite(FlxG.width - 28, 8);
		if (Assets.exists("assets/costumes/pauseButton.png"))
		{
			pauseBtn.loadGraphic("assets/costumes/pauseButton.png");
		}
		else
		{
			pauseBtn.makeGraphic(20, 20, FlxColor.WHITE);
		}
		pauseBtn.scrollFactor.set(0, 0);
		add(pauseBtn);

		debugGroup = new FlxGroup();
		debugText = new FlxText(8, 8, FlxG.width - 16, "", 16);
		debugText.font = FONT_MAIN;
		debugText.color = FlxColor.YELLOW;
		debugText.setBorderStyle(SHADOW, FlxColor.BLACK, 2);
		debugGroup.add(debugText);
		add(debugGroup);

		loadRoom(currentRoomId);

		applyDebugVisibility();
		subStateClosed.add(function(_) applyDebugVisibility());
	}

	override public function update(elapsed:Float):Void
	{
		if (DebugSettings.debugMap)
		{
			if (FlxG.keys.justPressed.F1)
			{
				debugVisible = !debugVisible;
				applyDebugVisibility();
			}

			if (debugVisible)
			{
				handleDebugControls();
			}
		}

		if (canWalk && !dialogueBox.isActive)
		{
			handleMovement(elapsed);
		}
		else
		{
			kris.isWalking = false;
		}

		if (activeController != null)
		{
			activeController.onUpdate(this, elapsed);
		}

		super.update(elapsed);

		syncRoomPositions();
		checkSpecialHitboxes();

		if (DebugSettings.debugMap && debugVisible)
		{
			updateDebugHud(elapsed);
		}

		var pauseTriggered:Bool = FlxG.keys.justPressed.ESCAPE || FlxG.keys.justPressed.P;
		if (FlxG.gamepads.lastActive != null && FlxG.gamepads.lastActive.justPressed.START)
		{
			pauseTriggered = true;
		}
		if (pauseBtn != null && Cursor.justPressed && Cursor.overlaps(pauseBtn))
		{
			pauseTriggered = true;
		}

		if (pauseTriggered && (dialogueBox == null || !dialogueBox.isActive))
		{
			openSubState(new PauseSubState(false));
		}
	}

	override public function destroy():Void
	{
		if (activeController != null)
		{
			activeController.onExit(this);
			activeController = null;
		}
		clearSpecialHitboxes();
		stopRoomMusic();
		super.destroy();
	}

	public function insertAboveHitboxes(obj:FlxBasic):Void
	{
		var idx:Int = members.indexOf(kris);
		if (idx < 0)
		{
			add(obj);
		}
		else
		{
			insert(idx, obj);
		}
	}

	public function loadRoom(roomId:String):Void
	{
		if (activeController != null)
		{
			activeController.onExit(this);
			activeController = null;
		}

		var found:RoomConfig = rooms[0];
		for (r in rooms)
		{
			if (r.id == roomId)
			{
				found = r;
				break;
			}
		}

		activeRoom = found;
		activeController = activeRoom.controller;
		currentRoomId = activeRoom.id;
		kris.worldType = activeRoom.worldType;
		kris.resetPose();
		roomScale = activeRoom.roomScale;

		roomBg.loadGraphic(activeRoom.bgPath);
		roomHitboxes.loadGraphic(activeRoom.hitboxPath);
		roomHitboxes.alpha = 0.0;
		buildSpecialHitboxes(activeRoom.specialHitboxes);

		canWalk = true;

		if (activeController != null)
		{
			activeController.onEnter(this);
		}

		respawnPlayer();
		applyRoomScale();

		applyDebugVisibility();

		syncRoomPositions();
		playRoomMusic(activeRoom.musicPath);
	}

	private function clearSpecialHitboxes():Void
	{
		for (inst in specialHitboxInstances)
		{
			remove(inst.sprite, true);
			inst.sprite.destroy();
		}
		specialHitboxInstances = [];
	}

	private function buildSpecialHitboxes(configs:Array<SpecialHitboxConfig>):Void
	{
		clearSpecialHitboxes();
		if (configs == null) return;

		var insertIndex:Int = members.indexOf(roomHitboxes) + 1;
		if (insertIndex < 0) insertIndex = 0;

		for (cfg in configs)
		{
			var spr = new FlxSprite();
			spr.loadGraphic(cfg.imagePath);
			spr.alpha = 0.0;
			insert(insertIndex++, spr);

			specialHitboxInstances.push({
				config: cfg,
				sprite: spr,
				wasTouching: false
			});
		}
	}

	private function checkSpecialHitboxes():Void
	{
		for (inst in specialHitboxInstances)
		{
			var touching:Bool = FlxG.pixelPerfectOverlap(kris.hitbox, inst.sprite);
			if (touching)
			{
				if (inst.config.continuous == true || !inst.wasTouching)
				{
					inst.wasTouching = true;
					if (inst.config.onTrigger != null)
					{
						inst.config.onTrigger();
					}
					if (!active || currentRoomId != activeRoom.id) return;
				}
			}
			else
			{
				inst.wasTouching = false;
			}
		}
	}

	private function respawnPlayer():Void
	{
		playerX = activeRoom.spawnX;
		playerY = activeRoom.spawnY;
		syncRoomPositions();
	}

	private function applyRoomScale():Void
	{
		roomBg.scale.set(roomScale, roomScale);
		roomBg.updateHitbox();

		roomHitboxes.scale.set(roomScale, roomScale);
		roomHitboxes.updateHitbox();

		for (inst in specialHitboxInstances)
		{
			inst.sprite.scale.set(roomScale, roomScale);
			inst.sprite.updateHitbox();
		}

		if (activeController != null)
		{
			activeController.onScale(this, roomScale);
		}
	}

	public function playRoomMusic(musicPath:String):Void
	{
		stopRoomMusic();
		if (musicPath != null && musicPath != "")
		{
			FlxG.sound.playMusic(musicPath, 1.0, true);
		}
	}

	public function stopRoomMusic():Void
	{
		if (FlxG.sound.music != null)
		{
			FlxG.sound.music.stop();
		}
	}

	private function handleMovement(elapsed:Float):Void
	{
		var moveX:Float = 0;
		var moveY:Float = 0;

		var left:Bool = FlxG.keys.anyPressed([LEFT, A]);
		var right:Bool = FlxG.keys.anyPressed([RIGHT, D]);
		var up:Bool = FlxG.keys.anyPressed([UP, W]);
		var down:Bool = FlxG.keys.anyPressed([DOWN, S]);

		var gamepad = FlxG.gamepads.lastActive;
		if (gamepad != null)
		{
			if (gamepad.pressed.DPAD_LEFT || gamepad.analog.value.LEFT_STICK_X < -0.25) left = true;
			if (gamepad.pressed.DPAD_RIGHT || gamepad.analog.value.LEFT_STICK_X > 0.25) right = true;
			if (gamepad.pressed.DPAD_UP || gamepad.analog.value.LEFT_STICK_Y < -0.25) up = true;
			if (gamepad.pressed.DPAD_DOWN || gamepad.analog.value.LEFT_STICK_Y > 0.25) down = true;
		}

		if (left) moveX -= 1;
		if (right) moveX += 1;
		if (up) moveY -= 1;
		if (down) moveY += 1;

		if (moveX != 0 && moveY != 0)
		{
			moveX *= 0.7071;
			moveY *= 0.7071;
		}

		if (moveX == 0 && moveY == 0)
		{
			var pointerX:Float = 0;
			var pointerY:Float = 0;
			var hasPointer:Bool = false;

			#if FLX_TOUCH
			for (touch in FlxG.touches.list)
			{
				if (touch.pressed)
				{
					pointerX = touch.x;
					pointerY = touch.y;
					hasPointer = true;
					break;
				}
			}
			#end

			if (!hasPointer && FlxG.mouse.pressed)
			{
				pointerX = FlxG.mouse.x;
				pointerY = FlxG.mouse.y;
				hasPointer = true;
			}

			if (hasPointer)
			{
				var krisCenterX:Float = (kris != null && kris.sprite != null) ? (kris.sprite.x + (kris.sprite.width * 0.5)) : (FlxG.width / 2);
				var krisCenterY:Float = (kris != null && kris.sprite != null) ? (kris.sprite.y + (kris.sprite.height * 0.5)) : (FlxG.height / 2);
				var dx:Float = pointerX - krisCenterX;
				var dy:Float = pointerY - krisCenterY;
				var dist:Float = Math.sqrt(dx * dx + dy * dy);

				if (dist > TOUCH_DEADZONE)
				{
					moveX = dx / dist;
					moveY = dy / dist;
				}
			}
		}

		kris.isWalking = (moveX != 0 || moveY != 0);

		if (kris.isWalking)
		{
			if (Math.abs(moveX) > Math.abs(moveY))
			{
				kris.lastDir = (moveX < 0) ? "left" : "right";
			}
			else
			{
				kris.lastDir = (moveY < 0) ? "up" : "down";
			}

			var noclip:Bool = DebugSettings.noclip || (DebugSettings.debugMap && debugVisible && FlxG.keys.pressed.SHIFT);

			var speed:Float = noclip ? WALK_SPEED * 2.5 : WALK_SPEED;

			playerX += moveX * speed * elapsed;
			playerY += moveY * speed * elapsed;
			syncRoomPositions();

			if (!noclip && FlxG.pixelPerfectOverlap(kris.hitbox, roomHitboxes))
			{
				AchievementHelper.unlock("hitbox");
				respawnPlayer();
			}
		}
	}

	public function syncRoomPositions():Void
	{
		var centerX:Float = FlxG.width / 2;
		var centerY:Float = FlxG.height / 2;

		if (currentRoomId == "jevil")
		{
			roomBg.x = (FlxG.width - roomBg.width) * 0.5;
			roomBg.y = (FlxG.height - roomBg.height) * 0.5;
			kris.useCenterLock = false;
			kris.setPosition(
				roomBg.x + playerX - (kris.sprite.width * 0.5),
				roomBg.y + playerY - (kris.sprite.height * 0.5)
			);
		}
		else
		{
			roomBg.x = centerX - playerX;
			roomBg.y = centerY - playerY;
			kris.useCenterLock = true;
		}

		roomHitboxes.x = roomBg.x;
		roomHitboxes.y = roomBg.y;

		for (inst in specialHitboxInstances)
		{
			inst.sprite.x = roomBg.x;
			inst.sprite.y = roomBg.y;
		}

		if (activeController != null)
		{
			activeController.onSync(this, roomBg.x, roomBg.y, roomScale);
		}
	}

	private function applyDebugVisibility():Void
	{
		var showHud:Bool = DebugSettings.debugMap && debugVisible;
		var showBoxes:Bool = showHud || DebugSettings.showHitboxes;
		debugGroup.visible = showHud;
		roomHitboxes.alpha = showBoxes ? HITBOX_ALPHA : 0.0;
		kris.setDebugHitboxVisible(showBoxes);

		for (inst in specialHitboxInstances)
		{
			inst.sprite.alpha = showBoxes ? HITBOX_ALPHA : 0.0;
		}
	}

	private function handleDebugControls():Void
	{
		if (FlxG.keys.justPressed.R)
		{
			var idx:Int = 0;
			for (i in 0...rooms.length)
			{
				if (rooms[i].id == currentRoomId)
				{
					idx = (i + 1) % rooms.length;
					break;
				}
			}
			loadRoom(rooms[idx].id);
		}

		if (FlxG.keys.justPressed.TAB)
		{
			kris.worldType = (kris.worldType == "dark") ? "light" : "dark";
		}

		if (FlxG.keys.anyJustPressed([MINUS, NUMPADMINUS]))
		{
			roomScale = Math.max(0.25, Math.round((roomScale - 0.25) * 100) / 100);
			applyRoomScale();
		}
		if (FlxG.keys.anyJustPressed([PLUS, NUMPADPLUS]))
		{
			roomScale = Math.round((roomScale + 0.25) * 100) / 100;
			applyRoomScale();
		}

		if (FlxG.keys.justPressed.C)
		{
			var snippet:String =
				'spawnX: ${Math.round(playerX)},\n' +
				'spawnY: ${Math.round(playerY)},\n' +
				'roomScale: ${roomScale}';

			System.setClipboard(snippet);
			copyFeedbackTimer = 2.0;
		}
	}

	private function updateDebugHud(elapsed:Float):Void
	{
		if (copyFeedbackTimer > 0)
		{
			copyFeedbackTimer -= elapsed;
		}

		var copiedMsg:String = (copyFeedbackTimer > 0) ? "  [COPIED TO CLIPBOARD!]" : "";
		debugText.text =
			'DEBUG (F1 Hide) | R: Room (${currentRoomId}) | Tab: ${kris.worldType.toUpperCase()} | Shift: Noclip$copiedMsg\n' +
			'Spawn -> X: ${Math.round(playerX)}, Y: ${Math.round(playerY)} | Room Scale (-/+): ${roomScale} | Specials: ${specialHitboxInstances.length}\n' +
			'Press [C] to copy spawnX / spawnY / roomScale';
	}
}