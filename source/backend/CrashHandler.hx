package backend;

import flixel.util.FlxSignal.FlxTypedSignal;
import haxe.CallStack;
import haxe.Exception;
import openfl.Lib;
import openfl.events.Event;
import openfl.events.UncaughtErrorEvent;
import sys.FileSystem;
import sys.io.File;

typedef CrashInfo = {
	var message:String;
	var stack:String;
	var time:String;
    var report:String;
}

class CrashHandler {
	public static var onCrash:FlxTypedSignal<CrashInfo->Void> = new FlxTypedSignal<CrashInfo->Void>();

	static var crashed:Bool = false;

	public static function init():Void {
		Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, onUncaughtError);
	}

	static function onUncaughtError(event:UncaughtErrorEvent):Void {
		if (crashed)
			return;

		crashed = true;

		var error:Dynamic = event.error;

		var message:String = Std.string(error);
		var stack:String = "";

		if (Std.isOfType(error, Exception)) {
			var exception:Exception = cast error;

			message = exception.message;
			stack = exception.details();
		} else {
			stack = CallStack.toString(CallStack.exceptionStack(true));
		}

		if (stack == null || stack.length == 0)
			stack = "Stack trace unavailable.";

		var info:CrashInfo = {
			message: message,
			stack: stack,
			time: Date.now().toString(),
            report: ""
		};

        info.report = ""
            + "=== CRASH REPORT ===\n" 
            + "Time: " + info.time + "\n\n" 
            + "Message:\n" + info.message + "\n\n" 
            + "Stack Trace:\n" + info.stack + "\n";

		trace(info.report);

		#if sys
		try {
			var directory:String = "crashes";

			if (!FileSystem.exists(directory))
				FileSystem.createDirectory(directory);

			var filename:String = "crash-" + Date.now().getTime() + ".log";

			File.saveContent(directory + "/" + filename, info.report);
		} catch (e:Exception) {
			trace("Failed to save crash report: " + e.details());
		}
		#end

		event.preventDefault();

		var stage = Lib.current.stage;

		if (stage != null) {
			var handler:Event->Void = null;

			handler = function(_:Event):Void {
				stage.removeEventListener(Event.ENTER_FRAME, handler);
				onCrash.dispatch(info);
			};

			stage.addEventListener(Event.ENTER_FRAME, handler);
		} else {
			onCrash.dispatch(info);
		}
	}
}
