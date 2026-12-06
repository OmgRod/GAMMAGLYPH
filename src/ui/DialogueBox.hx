package ui;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.input.gamepad.FlxGamepad;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import openfl.utils.Assets;
import utils.Cursor;
import utils.TranslationService;

typedef DialogueLine = {
	var text:String;
	var ?character:String;
	var ?mood:String;
	var ?delay:Float;
	var ?font:String;
	var ?voiceClip:String;
}

private enum DialogueToken {
	TextChar(char:String);
	Newline;
	Delay(seconds:Float);
}

class DialogueBox extends FlxGroup
{
	public static var closedTicks:Int = -1;
	public static var isAnyOpen:Bool = false;
	public var isActive(default, null):Bool = false;
	public var isTop(default, null):Bool = false;

	private var boxSprite:FlxSprite;
	private var portraitSprite:FlxSprite;
	private var textObj:FlxText;

	private var queue:Array<DialogueLine> = [];
	private var onComplete:() -> Void;

	private var tokens:Array<DialogueToken> = [];
	private var tokenIndex:Int = 0;
	private var currentCharacter:String = "";
	private var baseDelay:Float = 0.03;
	private var isTyping:Bool = false;
	private var stepTimer:FlxTimer;

	private var currentVoicePool:Array<String> = null;
	private var currentVoiceClip:String = null;
	private var activeVoiceSound:FlxSound = null;
	private var voiceCooldown:Float = 0;

	private static inline var DEFAULT_FONT:String = "assets/fonts/determination.ttf";
	private static inline var VOICE_POOL_COOLDOWN:Float = 0.12;

	public function new()
	{
		super();

		stepTimer = new FlxTimer();

		boxSprite = new FlxSprite();
		boxSprite.loadGraphic("assets/costumes/textbox.png");
		boxSprite.screenCenter();
		add(boxSprite);

		portraitSprite = new FlxSprite();
		portraitSprite.scale.set(2, 2);
		portraitSprite.visible = false;
		add(portraitSprite);

		textObj = new FlxText(70, 325, 500, "", 16);
		textObj.font = DEFAULT_FONT;
		textObj.color = FlxColor.WHITE;
		textObj.alignment = FlxTextAlign.LEFT;
		textObj.antialiasing = false;
		textObj.textField.antiAliasType = openfl.text.AntiAliasType.NORMAL;
		textObj.textField.sharpness = 400;
		add(textObj);

		setVisibleState(false);
	}

	public function start(lines:Array<DialogueLine>, ?onComplete:() -> Void):Void
	{
		startInternal(lines, onComplete, true);
	}

	public function startWithoutTranslation(lines:Array<DialogueLine>, ?onComplete:() -> Void):Void
	{
		startInternal(lines, onComplete, false);
	}

	private function startInternal(lines:Array<DialogueLine>, ?onComplete:() -> Void, translate:Bool):Void
	{
		if (lines == null || lines.length == 0)
		{
			if (onComplete != null)
				onComplete();
			return;
		}

		this.queue = [
			for (line in lines)
				{
					text: translate ? TranslationService.get(line.text) : line.text,
					character: line.character,
					delay: line.delay
				}
		];
		this.onComplete = onComplete;
		this.isActive = true;
		isAnyOpen = true;
		if (FlxG.state != null && FlxG.state.members.indexOf(this) != -1)
		{
			FlxG.state.remove(this, true);
			FlxG.state.add(this);
		}
		setVisibleState(true);
		nextLine();
	}

	public function showSingle(text:String, ?character:String, ?mood:String, delay:Float = 0.03, ?onComplete:() -> Void):Void
	{
		start([{text: text, character: character, mood: mood, delay: delay}], onComplete);
	}

	public function setPositionTop(top:Bool):Void
	{
		isTop = top;
		var offsetY:Float = isTop ? -260 : 0;
		boxSprite.x = 0;
		boxSprite.y = offsetY;
		textObj.y = 325 + offsetY;
		if (portraitSprite.visible)
		{
			portraitSprite.y = (365 + offsetY) - (portraitSprite.height / 2);
		}
	}

	private function getTennaVoiceClips():Array<String>
	{
		var clips:Array<String> = [];
		for (i in 1...11)
		{
			clips.push('assets/sounds/dialog/tenna/snd_tv_voice_short_$i.wav');
		}
		return clips;
	}

	private function getFloweryVoiceClips():Array<String>
	{
		var clips:Array<String> = [];
		for (i in 1...4)
		{
			clips.push('assets/sounds/dialog/flowery/snd_flowery_voicenoise_$i.wav');
		}
		return clips;
	}

	private function resolveVoicePool(character:String):Array<String>
	{
		return switch (character)
		{
			case "tenna":
				getTennaVoiceClips();
			case "flowery":
				getFloweryVoiceClips();
			default:
				null;
		}
	}

	private function getBlipSoundPath():String
	{
		if (currentVoicePool != null && currentVoicePool.length > 0)
		{
			return FlxG.random.getObject(currentVoicePool);
		}
		if (currentCharacter == null || currentCharacter == "")
		{
			return "assets/sounds/dialog/snd_txt.wav";
		}
		return 'assets/sounds/dialog/snd_txt$currentCharacter.wav';
	}

	private function stopActiveVoiceSound():Void
	{
		if (activeVoiceSound != null)
		{
			activeVoiceSound.stop();
			activeVoiceSound = null;
		}
	}

	private function playVoiceBlip():Void
	{
		if (currentVoicePool != null)
		{
			if (voiceCooldown > 0)
				return;

			var path = getBlipSoundPath();
			if (Assets.exists(path))
			{
				activeVoiceSound = FlxG.sound.play(path);
			}
			voiceCooldown = VOICE_POOL_COOLDOWN;
		}
		else
		{
			var path = getBlipSoundPath();
			if (Assets.exists(path))
			{
				FlxG.sound.play(path);
			}
		}
	}

	private function nextLine():Void
	{
		stepTimer.cancel();
		stopActiveVoiceSound();

		if (queue.length == 0)
		{
			close();
			return;
		}

		var line = queue.shift();
		currentCharacter = line.character != null ? line.character : "";
		currentVoiceClip = (line.voiceClip != null && line.voiceClip != "") ? line.voiceClip : null;
		currentVoicePool = (currentVoiceClip == null) ? resolveVoicePool(currentCharacter) : null;
		voiceCooldown = 0;

		baseDelay = line.delay != null ? line.delay : 0.03;

		textObj.font = line.font != null ? line.font : DEFAULT_FONT;
		textObj.text = "";

		var hasPortrait:Bool = currentCharacter != "" && currentCharacter != "jok" && currentCharacter != "tenna" && currentCharacter != "sneo";
		var offsetY:Float = isTop ? -260 : 0;
		var portraitPath:String = "";

		if (hasPortrait)
		{
			var moodStr:String = (line.mood != null && line.mood != "") ? line.mood : "normal";
			portraitPath = 'assets/costumes/dialog/$currentCharacter-$moodStr.png';
			if (!Assets.exists(portraitPath))
				hasPortrait = false;
		}

		if (hasPortrait)
		{
			portraitSprite.loadGraphic(portraitPath);
			portraitSprite.updateHitbox();
			portraitSprite.x = 100 - (portraitSprite.width / 2);
			portraitSprite.y = (365 + offsetY) - (portraitSprite.height / 2);
			portraitSprite.visible = true;

			textObj.x = 160;
			textObj.fieldWidth = 450;
		}
		else
		{
			portraitSprite.visible = false;
			textObj.x = 70;
			textObj.fieldWidth = 500;
		}

		textObj.y = 325 + offsetY;

		if (currentVoiceClip != null && Assets.exists(currentVoiceClip))
		{
			activeVoiceSound = FlxG.sound.play(currentVoiceClip);
		}

		tokens = parseDialogue(line.text);
		tokenIndex = 0;
		isTyping = true;
		processNextToken();
	}

	private function processNextToken():Void
	{
		if (tokenIndex >= tokens.length)
		{
			isTyping = false;
			return;
		}

		var token = tokens[tokenIndex++];
		switch (token)
		{
			case TextChar(ch):
				textObj.text += ch;
				if (ch != " " && currentVoiceClip == null)
				{
					playVoiceBlip();
				}
				stepTimer.start(baseDelay, (_) -> processNextToken());

			case Newline:
				textObj.text += "\n";
				stepTimer.start(baseDelay, (_) -> processNextToken());

			case Delay(seconds):
				var extraWait:Float = Math.max(0.01, seconds);
				stepTimer.start(extraWait, (_) -> processNextToken());
		}
	}

	private function parseDialogue(raw:String):Array<DialogueToken>
	{
		var result:Array<DialogueToken> = [];
		var i:Int = 0;

		while (i < raw.length)
		{
			var ch:String = raw.charAt(i);
			if (ch == "<")
			{
				var closeIdx:Int = raw.indexOf(">", i + 1);
				if (closeIdx != -1)
				{
					var tag:String = raw.substring(i + 1, closeIdx);
					if (tag == "br")
					{
						result.push(Newline);
					}
					else if (StringTools.startsWith(tag, "wait="))
					{
						var waitVal:Null<Float> = Std.parseFloat(tag.substr(5));
						if (waitVal != null && !Math.isNaN(waitVal))
						{
							result.push(Delay(waitVal));
						}
					}
					i = closeIdx + 1;
					continue;
				}
			}

			result.push(TextChar(ch));
			i++;
		}

		return result;
	}

	private function finishTyping():Void
	{
		stepTimer.cancel();
		while (tokenIndex < tokens.length)
		{
			switch (tokens[tokenIndex++])
			{
				case TextChar(ch):
					textObj.text += ch;
				case Newline:
					textObj.text += "\n";
				case Delay(_):
			}
		}
		isTyping = false;
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!isActive)
			return;

		if (voiceCooldown > 0)
		{
			voiceCooldown -= elapsed;
		}

		var pad:FlxGamepad = FlxG.gamepads.lastActive;

		var skipToNext:Bool = FlxG.keys.justPressed.C
			|| (pad != null && pad.justPressed.Y);

		if (skipToNext)
		{
			stepTimer.cancel();
			isTyping = false;
			nextLine();
			return;
		}

		var skipTypewriter:Bool = FlxG.keys.justPressed.X
			|| FlxG.keys.justPressed.SHIFT
			|| (pad != null && pad.justPressed.B);

		if (skipTypewriter)
		{
			if (isTyping)
			{
				finishTyping();
			}
			return;
		}

		var clickedBox:Bool = Cursor.justPressed && Cursor.overlaps(boxSprite);
		var confirmInput:Bool = clickedBox
			|| FlxG.keys.justPressed.Z
			|| FlxG.keys.justPressed.ENTER
			|| FlxG.keys.justPressed.SPACE
			|| (pad != null && pad.justPressed.A);

		if (confirmInput)
		{
			if (isTyping)
			{
				finishTyping();
			}
			else
			{
				nextLine();
			}
		}
	}

	private function close():Void
	{
		stepTimer.cancel();
		stopActiveVoiceSound();
		isActive = false;
		isAnyOpen = false;
		closedTicks = FlxG.game.ticks;
		isTyping = false;
		setVisibleState(false);

		if (onComplete != null)
		{
			var cb = onComplete;
			onComplete = null;
			cb();
		}
	}

	private function setVisibleState(val:Bool):Void
	{
		visible = val;
		boxSprite.visible = val;
		textObj.visible = val;
		if (!val)
			portraitSprite.visible = false;
	}
}