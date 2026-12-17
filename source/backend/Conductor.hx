package backend;

typedef ConductorSignal = flixel.util.FlxSignal.FlxTypedSignal<Int->Void>;

class Conductor {
    public static var instance:Conductor;

    public var time(default,set):Float = 0;
    public var offset:Float = 120;

    public var beats:Int = 0;
    public var steps:Int = 0;

    public var bpm:Float = 120;

    public var crochet:Float = 500;
	public var stepCrochet:Float = 125;

    public var onBeatTick:ConductorSignal;
    public var onStepTick:ConductorSignal;

    private var _lastBeats:Int = 0;
    private var _lastSteps:Int = 0;

    public function new(assign:Bool = true) {
        if (assign) instance = this;
        updateBPM(120);

        onBeatTick = new ConductorSignal();
        onStepTick = new ConductorSignal();
    }

    public function destroy() {
        onBeatTick.removeAll();
        onStepTick.removeAll();
    }

    public function updateBPM(newBPM:Float = 120) {
        bpm = newBPM;
        crochet = ((60 / bpm) * 1000);
        stepCrochet = crochet / 4;
    }


    private function set_time(nTime:Float):Float {
        time = nTime;
        steps = Std.int(nTime / stepCrochet);
        beats = Std.int(steps / 4);

        _checkTicks();
        return nTime;
    }

    private function _checkTicks() {
        if (_lastBeats != beats) {
            onBeatTick.dispatch(beats);
            _lastBeats = beats;
        }

        if (_lastSteps != steps) {
            onStepTick.dispatch(beats);
            _lastSteps = steps;
        }
    }
}