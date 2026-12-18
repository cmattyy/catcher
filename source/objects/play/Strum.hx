package objects.play;

import backend.Constants;
import backend.Judgement;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.effects.particles.FlxEmitter;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import flixel.util.FlxGradient;
import objects.play.Note;

class Strum extends FlxSprite {
	public var hitEffect:FlxSprite;
	public var particles:FlxEmitter;
	public var selfParticle:FlxEmitter;

	public function new() {
		super();

		makeGraphic(Constants.STRUM_WIDTH + Constants.STRUM_ADDITIONAL_WIDTH, Constants.STRUM_HEIGHT);

		hitEffect = FlxGradient.createGradientFlxSprite(Std.int(width), Std.int(FlxG.height - height - Constants.STRUM_BOTTOM_MARGIN),
			[0xFFFFFFFF, 0x00000000], 1, 270);
		hitEffect.blend = ADD;
		hitEffect.scale.y = 0;
		hitEffect.origin.set(hitEffect.width / 2, hitEffect.height);
		hitEffect.alpha = 0;

		particles = new FlxEmitter(0, 0, 60);
		particles.blend = ADD;
		particles.makeParticles(4, 4, 0xFFFFFFFF, 60);
		particles.launchMode = SQUARE;
		particles.velocity.set(-10, -120, 10, -20);
		particles.acceleration.set(0, -40, 0, -60);
		particles.alpha.set(1, 1, 0, 0);
		particles.lifespan.set(0.5, 0.8);

		selfParticle = new FlxEmitter(0, 0, 40);
		selfParticle.makeParticles(3, 3, 0xFFFFFFFF, 40);
		selfParticle.launchMode = SQUARE;
		selfParticle.velocity.set(-30, -80, 30, -20);
		selfParticle.acceleration.set(0, -20, 0, -40);
		selfParticle.alpha.set(0.8, 0.8, 0, 0);
		selfParticle.lifespan.set(0.3, 0.6);
		selfParticle.start(false, 0.04, 0);
	}

	override function update(elapsed:Float) {
		super.update(elapsed);

		selfParticle.setPosition(x, y + height);
		selfParticle.setSize(width, 0);
		selfParticle.update(elapsed);

		particles.setSize(width, 0);
		particles.update(elapsed);

		hitEffect.update(elapsed);
	}

	override function draw() {
		hitEffect.setPosition(x, y - hitEffect.height);
		hitEffect.draw();

		particles.draw();
		selfParticle.draw();

		super.draw();
	}

	override function destroy() {
		particles.destroy();
		super.destroy();
	}

	public function noteHit(note:Note, ?x:Float) {
		FlxTween.cancelTweensOf(hitEffect);
		FlxTween.cancelTweensOf(this);

		var judgeColor:FlxColor = Judgement.getColor(note.rating);

		hitEffect.color = judgeColor;
		hitEffect.scale.set(1, 1);
		hitEffect.alpha = 0.8;

		offset.y = -20;

		FlxTween.tween(this, {
			"offset.y": 0,
		}, 0.2, {
			ease: FlxEase.backOut
		});

		FlxTween.tween(hitEffect, {
			"scale.x": 0,
			"scale.y": 0,
			alpha: 0
		}, 1, {
			ease: FlxEase.quadOut
		});

		particles.setPosition(x ?? note.x, y);
		particles.setSize(note.width, 0);
		particles.color.set(judgeColor, judgeColor, judgeColor, judgeColor);
		particles.start(true, 0, 20);
	}
}
