package backend;

import backend.types.Chart;
import haxe.io.Path;
import sys.FileSystem;

typedef Song = {
    path:String,
    audioPath:String,
    ?videoPath:String,
    ?iconPath:String,
    chart:Chart
}

class Paths {
    public static final SONGS_DIRECTORY:String = 'songs/';

    public static function sound(key:String):String {
        return 'assets/sounds/$key.ogg';
    }

    public static function image(key:String):String {
        return 'assets/images/$key.png';
    }

    public static function font(key:String):String {
        return 'assets/fonts/$key.ttf';
    }

    public static function song(key:String):String {
        return 'songs/$key';
    }

    public static function video(key:String):String {
        return song('$key/video.mp4');
    }

    public static function getAvailableSongs():Array<Song> {
        var songs:Array<Song> = [];
        trace('getting song list');
        
        for (item in FileSystem.readDirectory(SONGS_DIRECTORY)) {
            var path:String = Path.join([SONGS_DIRECTORY, item]);
            if (!isValidDirectory(path)) 
                continue;
            trace(path);

            var chartPath:String = Path.join([path, 'chart.json']);
            var audioPath:String = Path.join([path, 'audio.ogg']);
            var videoPath:String = Path.join([path, 'video.mp4']);
            var iconPath:String = Path.join([path, 'icon.png']);
            if (!isValidFile(chartPath) || !isValidFile(audioPath))
                continue;
            trace('found chart file and audio file');

            songs.push({
                path: path,
                audioPath: audioPath,
                videoPath: videoPath,
                iconPath: iconPath,
                chart: Chart.loadFile(chartPath)
            });
        }
        return songs;
    }

    public static function isValidDirectory(path:String):Bool {
        return FileSystem.exists(path) && FileSystem.isDirectory(path);
    }

    public static function isValidFile(path:String):Bool {
        return FileSystem.exists(path) && !FileSystem.isDirectory(path);
    }
}