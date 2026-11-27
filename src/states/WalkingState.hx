package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxTimer;
import objects.Kris;
import ui.DialogueBox;
#if DEBUG_MAP
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import openfl.system.System;
#end
#if NEWGROUNDS_ON
import io.newgrounds.NG;
#end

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
}

class WalkingState extends FlxState
{
	public static var canWalk:Bool = false;
	public static var ralseiKingSpoken:Bool = false;

	private static inline var FONT_MAIN:String = "assets/fonts/determination.ttf";
	private static inline var WALK_SPEED:Float = 150;
	private static inline var TOUCH_DEADZONE:Float = 12;
	private static inline var HITBOX_ALPHA:Float = 0.45;

	public var currentRoomId:String;

	private var rooms:Array<RoomConfig>;
	private var activeRoom:RoomConfig;
	private var roomScale:Float = 1.0;

	private var playerX:Float = 0;
	private var playerY:Float = 0;

	private var roomBg:FlxSprite;
	private var roomHitboxes:FlxSprite;
	private var specialHitboxInstances:Array<SpecialHitboxInstance> = [];
	private var kingSprite:FlxSprite;
	private var kingOffsetX:Float = 0;
	private var kingOffsetY:Float = 0;
	private var kris:Kris;
	private var dialogueBox:DialogueBox;
	private var cutsceneTimer:FlxTimer;
	private var kingFadeTween:FlxTween;

	#if DEBUG_MAP
	private var debugVisible:Bool = true;
	private var debugGroup:FlxGroup;
	private var debugText:FlxText;
	private var copyFeedbackTimer:Float = 0;
	#end

	public function new(?initialRoom:String = "pre-king")
	{
		super();
		this.currentRoomId = initialRoom;
		initRooms();
	}

	private function initRooms():Void
	{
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
				specialHitboxes: [
					{
						id: "exit",
						imagePath: "assets/costumes/map/dogRoomExit.png",
						onTrigger: function()
						{
							stopRoomMusic();
							FlxG.switchState(() -> new TitleState());
						}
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
				specialHitboxes: [
					{
						id: "dialog",
						imagePath: "assets/costumes/map/preKingTrigger.png",
						onTrigger: function()
						{
							if (!ralseiKingSpoken)
							{
								startPreKingCutscene();
							}
						}
					}
				]
			},
			{
				id: "jevil",
				worldType: "dark",
				bgPath: "assets/costumes/map/jevil.png",
				hitboxPath: "assets/costumes/map/jevilHitboxes.png",
				musicPath: "assets/sounds/map/circus.ogg",
				spawnX: 339,
				spawnY: 476,
				roomScale: 1.0,
				specialHitboxes: []
			},
			{
				id: "queen",
				worldType: "dark",
				bgPath: "assets/costumes/map/queen.png",
				hitboxPath: "assets/costumes/map/queenHitboxes.png",
				musicPath: "assets/sounds/map/cyber.ogg",
				spawnX: 518,
				spawnY: 180,
				roomScale: 1.0,
				specialHitboxes: []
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
				specialHitboxes: []
			}
		];
	}

	override public function create():Void
	{
		super.create();

		cutsceneTimer = new FlxTimer();
		checkDogUnlock();

		roomBg = new FlxSprite();
		add(roomBg);

		roomHitboxes = new FlxSprite();
		roomHitboxes.alpha = 0.0;
		add(roomHitboxes);

		kris = new Kris();
		add(kris);

		kingSprite = new FlxSprite();
		kingSprite.loadGraphic("assets/costumes/map/king.png");
		kingSprite.alpha = 0.0;
		kingSprite.visible = false;
		add(kingSprite);

		dialogueBox = new DialogueBox();
		add(dialogueBox);

		#if DEBUG_MAP
		debugGroup = new FlxGroup();
		debugText = new FlxText(8, 8, FlxG.width - 16, "", 16);
		debugText.font = FONT_MAIN;
		debugText.color = FlxColor.YELLOW;
		debugText.setBorderStyle(SHADOW, FlxColor.BLACK, 2);
		debugGroup.add(debugText);
		add(debugGroup);
		#end

		loadRoom(currentRoomId);

		#if DEBUG_MAP
		applyDebugVisibility();
		#end

		canWalk = true;
	}

	override public function update(elapsed:Float):Void
	{
		#if DEBUG_MAP
		if (FlxG.keys.justPressed.F1)
		{
			debugVisible = !debugVisible;
			applyDebugVisibility();
		}

		if (debugVisible)
		{
			handleDebugControls();
		}
		#end

		if (canWalk && !dialogueBox.isActive)
		{
			handleMovement(elapsed);
		}
		else
		{
			kris.isWalking = false;
		}

		super.update(elapsed);

		syncRoomPositions();
		checkSpecialHitboxes();

		#if DEBUG_MAP
		if (debugVisible)
		{
			updateDebugHud(elapsed);
		}
		#end

		if (FlxG.keys.justPressed.ESCAPE)
		{
			stopRoomMusic();
			FlxG.switchState(() -> new TitleState());
		}
	}

	override public function destroy():Void
	{
		if (cutsceneTimer != null)
		{
			cutsceneTimer.cancel();
		}
		if (kingFadeTween != null)
		{
			kingFadeTween.cancel();
		}
		clearSpecialHitboxes();
		stopRoomMusic();
		super.destroy();
	}

	public function loadRoom(roomId:String):Void
	{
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
		currentRoomId = activeRoom.id;
		kris.worldType = activeRoom.worldType;
		kris.resetPose();
		roomScale = activeRoom.roomScale;

		if (currentRoomId == "pre-king")
		{
			ralseiKingSpoken = false;
			kingOffsetX = 0;
			kingOffsetY = 0;
			kingSprite.alpha = 0.0;
			kingSprite.visible = true;
		}
		else
		{
			kingSprite.visible = false;
			kingSprite.alpha = 0.0;
		}

		roomBg.loadGraphic(activeRoom.bgPath);
		roomHitboxes.loadGraphic(activeRoom.hitboxPath);
		roomHitboxes.alpha = 0.0;
		buildSpecialHitboxes(activeRoom.specialHitboxes);

		respawnPlayer();
		applyRoomScale();

		#if DEBUG_MAP
		applyDebugVisibility();
		#end

		syncRoomPositions();
		playRoomMusic(activeRoom.musicPath);
	}

	private function startPreKingCutscene():Void
	{
		canWalk = false;
		ralseiKingSpoken = true;

		dialogueBox.start([
			{
				text: "* Kris,<wait=0.3> we have finally reached the top!",
				character: "ral",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Beyond this point lies King...<wait=0.4> a foe of pure terror!",
				character: "ral",
				mood: "normal",
				delay: 0.025 + (1 / 30)
			}
		], function()
		{
			kingOffsetX = 0;
			kingOffsetY = 0;
			kingSprite.visible = true;
			kingSprite.alpha = 0.0;
			FlxG.sound.play("assets/sounds/dramatic.ogg");

			kingFadeTween = FlxTween.tween(kingSprite, {alpha: 1.0}, 3.5, {
				ease: FlxEase.quadOut,
				onComplete: function(_)
				{
					dialogueBox.start([
						{
							text: "* ...Wait,<wait=0.2> why is his intro sprite just a giant red question mark?",
							character: "ral",
							mood: "surprised1",
							delay: 0.03 + (1 / 30)
						},
						{
							text: "* Ummm...<wait=0.3> please pretend he looks intimidating!<wait=0.5><br>Here he comes!",
							character: "ral",
							mood: "surprised2",
							delay: 0.025 + (1 / 30)
						}
					], function()
					{
						runMoveKingSequence(3);
					});
				}
			});
		});
	}

	private function runMoveKingSequence(stepsRemaining:Int):Void
	{
		if (stepsRemaining <= 0)
		{
			cutsceneTimer.start(1.0, function(_)
			{
				startKingPostMoveDialogue();
			});
			return;
		}

		var dx:Float = -kingSprite.x + kingOffsetX;
		var dy:Float = -kingSprite.y + kingOffsetY;
		var dist:Float = Math.sqrt(dx * dx + dy * dy);

		cutsceneTimer.start(1.5, function(_)
		{
			if (dist > 0)
			{
				kingOffsetX += (dx / dist) * 25;
				kingOffsetY += (dy / dist) * 25;
				syncRoomPositions();
			}
			FlxG.sound.play("assets/sounds/attacks/impact.wav");
			runMoveKingSequence(stepsRemaining - 1);
		});
	}

	private function startKingPostMoveDialogue():Void
	{
		dialogueBox.start([
			{
				text: '* So... you must be the so-called<wait=0.5> "LIGHTERS"<wait=0.2>..?',
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* ...",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Do not look at me like that.",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Yes, I am a giant red question mark.",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* It is a... <wait=0.3> very intimidating fashion statement in the Dark World!",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* ...What do you mean it looks like a placeholder?!",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* Well..-",
				character: "sus",
				mood: "happy",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* SILENCE!",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			},
			{
				text: "* I WILL SHOW YOU JUST HOW GENUINE MY TERROR IS!",
				character: "king",
				mood: "q",
				delay: 0.025 + (1 / 30)
			}
		], function()
		{
			FlxG.save.data.playerHealth = 90;
			FlxG.save.flush();
			stopRoomMusic();
			// FlxG.switchState(() -> new BattleState("king"));
		});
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

		kingSprite.scale.set(roomScale, roomScale);
		kingSprite.updateHitbox();

		for (inst in specialHitboxInstances)
		{
			inst.sprite.scale.set(roomScale, roomScale);
			inst.sprite.updateHitbox();
		}
	}

	private function playRoomMusic(musicPath:String):Void
	{
		stopRoomMusic();
		if (musicPath != null && musicPath != "")
		{
			FlxG.sound.playMusic(musicPath, 1.0, true);
		}
	}

	private function stopRoomMusic():Void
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
				var dx:Float = pointerX - (FlxG.width / 2);
				var dy:Float = pointerY - (FlxG.height / 2);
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

			var noclip:Bool = false;
			#if DEBUG_MAP
			noclip = debugVisible && FlxG.keys.pressed.SHIFT;
			#end

			var speed:Float = noclip ? WALK_SPEED * 2.5 : WALK_SPEED;

			playerX += moveX * speed * elapsed;
			playerY += moveY * speed * elapsed;
			syncRoomPositions();

			if (!noclip && FlxG.pixelPerfectOverlap(kris.hitbox, roomHitboxes))
			{
				respawnPlayer();
			}
		}
	}

	private function syncRoomPositions():Void
	{
		var centerX:Float = FlxG.width / 2;
		var centerY:Float = FlxG.height / 2;

		roomBg.x = centerX - playerX;
		roomBg.y = centerY - playerY;

		roomHitboxes.x = roomBg.x;
		roomHitboxes.y = roomBg.y;

		kingSprite.x = roomBg.x + kingOffsetX;
		kingSprite.y = roomBg.y + kingOffsetY;

		for (inst in specialHitboxInstances)
		{
			inst.sprite.x = roomBg.x;
			inst.sprite.y = roomBg.y;
		}
	}

	#if DEBUG_MAP
	private function applyDebugVisibility():Void
	{
		debugGroup.visible = debugVisible;
		roomHitboxes.alpha = debugVisible ? HITBOX_ALPHA : 0.0;
		kris.setDebugHitboxVisible(debugVisible);

		for (inst in specialHitboxInstances)
		{
			inst.sprite.alpha = debugVisible ? HITBOX_ALPHA : 0.0;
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
	#end

	private function checkDogUnlock():Void
	{
		var wins:Int = (FlxG.save.data.wins != null) ? FlxG.save.data.wins : 0;

		if (wins >= 5)
		{
			FlxG.save.data.dogUnlocked = true;
			FlxG.save.flush();
			#if NEWGROUNDS_ON
			if (NG.core != null && NG.core.medals != null)
			{
				var medal = NG.core.medals.get(91216);
				if (medal != null && !medal.unlocked)
				{
					medal.sendUnlock();
				}
			}
			#end
		}
		else
		{
			FlxG.save.data.dogUnlocked = false;
			FlxG.save.flush();
		}
	}
}