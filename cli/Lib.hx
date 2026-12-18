package cli;

import haxe.Json;
import sys.FileSystem;
import sys.io.File;
import sys.io.Process;

class Lib {
	static final RESET:String = "\x1b[0m";
	static final GREEN:String = "\x1b[32m";
	static final RED:String = "\x1b[31m";
	static final YELLOW:String = "\x1b[33m";
	static final CYAN:String = "\x1b[36m";
	static final BOLD:String = "\x1b[1m";

	public static function main():Void {
		if (!FileSystem.exists("./lib.json")) {
			error("lib.json not found.");
			Sys.exit(1);
		}

		var list:Array<LibChild> = [];

		try {
			list = cast Json.parse(File.getContent("./lib.json"));
		} catch (e:Dynamic) {
			error('Failed to parse lib.json: ${e}');
			Sys.exit(1);
		}

		if (list == null) {
			error("Invalid library list.");
			Sys.exit(1);
		}

		for (lib in list) {
			if (lib == null || lib.name == null || StringTools.trim(lib.name) == "") {
				error("Invalid library entry.");
				Sys.exit(1);
			}

			var installed = getInstalled(lib.name);
			var version:String = lib.version;

			if (version != null && version != "") {
				if (installed.versions.contains(version)) {
					if (installed.current == version) {
						success('Already installed: ${lib.name} ${version}');
						continue;
					}

					Sys.println('${YELLOW}Switching ${lib.name} to ${version}${RESET}');

					if (!run("haxelib", ["set", lib.name, version])) {
						error('Failed to set ${lib.name} to ${version}.');
						Sys.exit(1);
					}

					success('Selected: ${lib.name} ${version}');
					continue;
				}
			} else if (installed.versions.length > 0) {
				success('Already installed: ${lib.name} - ${installed.current ?? ""}');
				continue;
			}

			var args:Array<String> = ["install", lib.name];

			if (version != null && version != "")
				args.push(version);

			if (lib.quiet != false)
				args.push("--quiet");

			Sys.println('${BOLD}${YELLOW}Installing: ${lib.name} ${version ?? ""}${RESET}');

			if (!run("haxelib", args)) {
				error('Failed to install: ${lib.name}');
				Sys.exit(1);
			}

			if (version != null && version != "") {
				if (!run("haxelib", ["set", lib.name, version])) {
					error('Failed to select ${lib.name} ${version}.');
					Sys.exit(1);
				}
			}

			success('Installed: ${lib.name}');
		}

		Sys.println("");

		if (!run("haxelib", ["list"])) {
			error("Failed to retrieve haxelib list.");
			Sys.exit(1);
		}

		Sys.println("");
		success("All libraries are ready.");
	}

	static function getInstalled(name:String):InstalledLib {
		var process:Process = new Process("haxelib", ["list"]);
		var output:String = process.stdout.readAll().toString();
		var errors:String = process.stderr.readAll().toString();
		var code:Int = process.exitCode();

		process.close();

		if (code != 0) {
			error('Failed to retrieve installed libraries: ${errors}');
			Sys.exit(1);
		}

		var result:InstalledLib = {
			current: null,
			versions: []
		};

		for (line in output.split("\n")) {
			var separator:Int = line.indexOf(":");

			if (separator == -1)
				continue;

			var libName:String = StringTools.trim(line.substr(0, separator));

			if (libName != name)
				continue;

			var entries:Array<String> = line.substr(separator + 1).split(" ");

			for (entry in entries) {
				entry = StringTools.trim(entry);
				entry = StringTools.replace(entry, "[", "");
				entry = StringTools.replace(entry, "]", "");

				if (entry == "")
					continue;

				if (line.indexOf('[${entry}]') != -1)
					result.current = entry;

				if (!result.versions.contains(entry))
					result.versions.push(entry);
			}

			break;
		}

		return result;
	}

	static function run(cmd:String, args:Array<String>):Bool {
		Sys.println('${CYAN}> ${cmd} ${args.join(" ")}${RESET}');
		return Sys.command(cmd, args) == 0;
	}

	static function success(message:String):Void {
		Sys.println('${GREEN}[✓] ${message}${RESET}');
	}

	static function error(message:String):Void {
		Sys.println('${BOLD}${RED}[✗] ${message}${RESET}');
	}
}

typedef LibChild = {
	name:String,
	?version:String,
	?quiet:Bool
}

typedef InstalledLib = {
	current:Null<String>,
	versions:Array<String>
}