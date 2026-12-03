package shaders;

import flixel.system.FlxAssets.FlxShader;

class SmashCutShader extends FlxShader
{
	@:glFragmentSource('
		#pragma header

		uniform float uSplitY;
		uniform float uShift;
		uniform vec2 uBoxMin;
		uniform vec2 uBoxMax;

		void main()
		{
			vec2 uv = openfl_TextureCoordv;

			if (uv.x >= uBoxMin.x && uv.x <= uBoxMax.x && uv.y >= uBoxMin.y && uv.y <= uBoxMax.y)
			{
				float dir = (uv.y < uSplitY) ? -1.0 : 1.0;
				uv.x += dir * uShift;
			}

			gl_FragColor = flixel_texture2D(bitmap, uv);
		}
	')
	public function new()
	{
		super();
		uSplitY.value = [0.5];
		uShift.value = [0.0];
		uBoxMin.value = [0.0, 0.0];
		uBoxMax.value = [1.0, 1.0];
	}
}
