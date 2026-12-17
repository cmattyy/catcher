package backend.shaders;

import flixel.addons.display.FlxRuntimeShader;

class BlurShader extends FlxRuntimeShader {
	public var amount(default, set):Float = 0;

	public function new(amount:Float = 0) {
		super('
			#pragma header

			uniform float amount;

			void main() {
				vec2 px = amount / openfl_TextureSize;
				vec4 sum = vec4(0.0);
				float total = 0.0;

				for (int x = -4; x <= 4; x++) {
					for (int y = -4; y <= 4; y++) {
						float w = exp(-float(x * x + y * y) / 16.0);
						sum += flixel_texture2D(bitmap, openfl_TextureCoordv + vec2(float(x), float(y)) * px) * w;
						total += w;
					}
				}

				gl_FragColor = sum / total;
			}
		');
		this.amount = amount;
	}

	function set_amount(value:Float):Float {
		amount = value;
		setFloat('amount', value);
		return value;
	}
}