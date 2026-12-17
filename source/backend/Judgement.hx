package backend;

enum JudgementType {
    Perfect;
    Good;
    Bad;
    Ew;
    Miss;
}

@:publicFields
class Judgement {
    static function toString(judgment:JudgementType):String {
        return switch (judgment) {
            case Perfect: "PERFECT!";
            case Good: "GOOD!";
            case Bad: "BAD...";
            case Ew: "EW.";
            case Miss: "MISS";
        };
    }

    static function getScore(judgment:JudgementType):Int {
        return switch (judgment) {
            case Perfect: 100;
            case Good: 80;
            case Bad: 50;
            case Ew: 25;
            case Miss: 0;
        };
    }

    static function getColor(judgment:JudgementType):Int {
        return switch (judgment) {
            case Perfect: 0xFF80D0FF;
            case Good: 0xFF00BA28;
            case Bad: 0xFFE47E00;
            case Ew: 0xFF9D6F6F;
            case Miss: 0xFFB30000;
        };
    }

    static function getHealth(judgment:JudgementType):Float {
        return switch (judgment) {
            case Perfect: 0.025;
            case Good: 0.015;
            case Bad: 0.005;
            case Ew: -0.015;
            case Miss: -0.05;
        };
    }
}