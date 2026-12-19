package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.tweens.FlxEase;
import objects.play.Curve;
import objects.play.Note;

class TestState extends FlxState
{
    override function create()
    {
        super.create();

        var note1:Note = new Note({time: 0, lane: 0});
        note1.setPosition(100, 100);

        var note2:Note = new Note({time: 0, lane: 0});
        note2.setPosition(700, 500);

        var curve = new Curve();
        curve.connect(note1, note2, FlxEase.backInOut);

        add(curve);
        add(note1);
        add(note2);
    }
	override function update(elapsed:Float) {
		super.update(elapsed);

		if (FlxG.keys.justPressed.C)
			crash();
	}

	function crash() {
		var lmao:FlxSprite = null;
		lmao.visible = true;
	}
}