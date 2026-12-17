package backend.types;

import haxe.Json;
import objects.play.Note.NoteData;
import sys.io.File;

typedef ChartMetadata = {
    var artist:String;
    var charter:String;
}

@:structInit
class Chart {
    public var name:String; 
    public var displayName:String;
    public var metadata:ChartMetadata;

    public var bpm:Float;
    public var scrollSpeed:Float;
    public var notes:Array<NoteData>;

    public static function create():Chart {
        return {
            name: "new-chart",
            displayName: "New Chart",
            metadata: {
                artist: '',
                charter: ''
            },
            bpm: 120,
            scrollSpeed: 1,
            notes: []
        };
    }

    public static function load(songId:String):Chart {
        return _load(Paths.song(songId) + "/chart.json", songId);
    }

    public static function loadFile(filePath:String):Chart {
        return _load(filePath);
    }

    static function _load(path:String, fallbackName:String = "song-id"):Chart {
        var data:Dynamic = Json.parse(File.getContent(path));
        var nt:Array<Dynamic> = data?.notes ?? [];
        return {
            name: data?.name ?? fallbackName,
            displayName: data?.displayName ?? "Song Name",
            metadata: {
                artist: data?.metadata?.artist ?? "Unknown Artist",
                charter: data?.metadata?.charter ?? "Unknown Charter"
            },
            bpm: data?.bpm ?? 120,
            scrollSpeed: data?.scrollSpeed ?? 1,
            notes: [
                for (note in nt) {
                    time: note.time,
                    lane: note.lane,
                    holds: note.holds
                }
            ]
        };
    }
}