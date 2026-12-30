import haxe.Http;
import haxe.Json;
import haxe.io.BytesInput;
import haxe.io.Path;
import haxe.zip.Entry;
import haxe.zip.Reader;
import sys.FileSystem;
import sys.io.File;
import sys.io.Process;

using StringTools;

/** A job of a run, as GitHub describes it. */
typedef Job = {
	var name:String;

	/** Null while it has not ended. */
	var conclusion:Null<String>;

	var html_url:String;
}

/** The jobs of a run. */
typedef Jobs = {
	var jobs:Array<Job>;
}

/** The runs of a workflow, newest first. */
typedef Runs = {
	var workflow_runs:Array<{id:Float}>;
}

/**
 * Says whether what is committed may be released, and what is missing when it may not.
 *
 * hxPush runs this as the `beforeCommand` of `.hxpush.json`, after its own checks and before it changes
 * anything, and stops when it fails. It asks four things: whether the workflow `tests` has passed on GitHub for
 * exactly this commit, whether `test/known-failing.txt` names nothing on hxcpp, HashLink/C or JavaScript, whether
 * the package holds the library and the fixes for hxcpp and works, and whether the changelog names the version.
 *
 *     haxe test/release.hxml
 *     HXS_RELEASE_WITHOUT="heaps sandbox" haxe test/release.hxml    leaves a job out by name, which it then says
 */
class Gate {
	/** What a package holds at its root, and nothing else. */
	static final PACKAGE:Array<String> = ['LICENSE', 'README.md', 'extraParams.hxml', 'haxelib.json', 'patches', 'src'];

	/** The folders of it that have to be there as they are. */
	static final WHOLE:Array<String> = ['patches', 'src'];

	static inline final DIR:String = 'bin_test/release';

	static inline final REPOSITORY:String = 'MeguminBOT/hxscript';

	static inline final WORKFLOW:String = 'tests.yml';

	static inline final KNOWN:String = 'test/known-failing.txt';

	/** What the library does not promise anything for. Every other name in the list stops a release. */
	static final UNSUPPORTED:Array<String> = ['eval', 'hlvm', 'neko', 'python', 'java', 'lua', 'php'];

	/** What the person releasing left out, by name. */
	static final without:Array<String> = [for (name in (Sys.getEnv('HXS_RELEASE_WITHOUT') ?? '').split(',')) if (name.trim() != '') name.trim()];

	/** The names in `without` that named something. */
	static final used:Array<String> = [];

	static final problems:Array<String> = [];

	public static function main():Void {
		tested();
		known();
		packaged();
		var version:Null<String> = changelog();

		for (name in without)
			if (!used.contains(name))
				problems.push('HXS_RELEASE_WITHOUT names $name, which is not something that is asked for');

		if (problems.length > 0) {
			Sys.println('Not to be released:');
			for (problem in problems)
				Sys.println('  - $problem');
			Sys.exit(1);
		}

		if (used.length > 0)
			Sys.println('Released without ' + used.join(', '));

		Sys.println('Ready to be released as $version');
	}

	/** What is released is what is committed, and the workflow has passed for that, job by job. */
	static function tested():Void {
		if (Results.source() != Results.committed())
			problems.push('src, test or extraParams.hxml is not what is committed');

		var commit:String = Results.git(['rev-parse', 'HEAD']).trim();
		var jobs:Array<Job> = [];

		try {
			var found:Runs = ask('actions/workflows/$WORKFLOW/runs?head_sha=$commit');
			if (found.workflow_runs.length == 0) {
				problems.push('GitHub has not tested ${commit.substr(0, 9)}: push it, and wait for the workflow called tests');
				return;
			}
			var listed:Jobs = ask('actions/runs/${found.workflow_runs[0].id}/jobs?per_page=100');
			jobs = listed.jobs;
		} catch (e:haxe.Exception) {
			problems.push('GitHub did not say whether its tests passed: ${e.message}');
			return;
		}

		if (jobs.length == 0)
			problems.push('the run on GitHub has no jobs');

		for (job in jobs)
			if (job.conclusion != 'success' && !leftOut(job.name))
				problems.push('on GitHub, ${job.name} ' + (job.conclusion == null ? 'has not ended yet' : 'ended with ${job.conclusion}') + ': ${job.html_url}');
	}

	/** Nothing is known to be wrong on a supported platform. This cannot be left out. */
	static function known():Void {
		var counts:Map<String, Int> = [];
		var columns:Array<String> = [];
		var total:Int = 0;

		for (line in File.getContent(KNOWN).split('\n')) {
			var text:String = line.trim();
			if (text == '' || text.startsWith('#'))
				continue;

			var parts:Array<String> = text.split('|');
			var left:Array<String> = [for (name in parts[0].split(',')) if (isSupported(name.trim(), parts[1])) name.trim()];
			if (left.length > 0)
				total++;

			for (name in left) {
				if (!counts.exists(name)) {
					counts[name] = 0;
					columns.push(name);
				}
				counts[name]++;
			}
		}

		if (total > 0)
			problems.push('$KNOWN still names $total wrong answers on supported platforms: ' + [for (name in columns) '$name ${counts[name]}'].join(', '));
	}

	/**
	 * @param name A column, a suite or a step, as the list names it.
	 * @param what The case, which for the step `closed-output` starts with the platform.
	 * @return Whether the library supports the platform it is about.
	 */
	static function isSupported(name:String, what:String):Bool {
		var platform:String = name == 'closed-output' ? what.split(',')[0] : name.replace('suite-', '').split('-')[0];
		return !UNSUPPORTED.contains(platform);
	}

	/** Asks GitHub about the repository. */
	static function ask<T>(what:String):T {
		var http:Http = new Http('https://api.github.com/repos/$REPOSITORY/$what');
		var body:Null<String> = null;
		var error:Null<String> = null;

		http.addHeader('User-Agent', 'hxscript-release-check');
		http.onData = data -> body = data;
		http.onError = message -> error = message;
		http.request(false);

		if (error != null)
			throw new haxe.Exception(error);

		return Json.parse(body);
	}

	/** The package, made as hxPush makes it, is the library with the fixes for hxcpp, and a host needs nothing beside it. */
	static function packaged():Void {
		clear(DIR);
		FileSystem.createDirectory(DIR);

		var found:Int = problems.length;
		var file:String = '$DIR/hxscript.zip';
		if (Results.git(['archive', '--format=zip', '--output=$file', 'HEAD']) == null) {
			problems.push('git archive does not make a package');
			return;
		}

		var names:Array<String> = [for (entry in Reader.readZip(new BytesInput(File.getBytes(file)))) if (!entry.fileName.endsWith('/')) entry.fileName];
		var roots:Array<String> = [];

		for (name in names) {
			var root:String = name.split('/')[0];
			if (!roots.contains(root))
				roots.push(root);
		}

		for (root in roots)
			if (!PACKAGE.contains(root))
				problems.push('the package would hold $root: see .gitattributes');

		for (name in PACKAGE)
			if (!roots.contains(name))
				problems.push('the package would not hold $name: see .gitattributes');

		for (folder in WHOLE) {
			var committed:Array<String> = Results.git(['ls-tree', '-r', '--name-only', 'HEAD', folder]).split('\n');
			if ([for (name in names) if (name.startsWith('$folder/')) name].length != committed.length)
				problems.push('the package would not hold all of $folder: see .gitattributes');
		}

		if (problems.length > found)
			return;

		var said:String = installed(file);
		if (said.indexOf('#said from the package') < 0)
			problems.push('a host built with the package does not work: ' + said.trim());
	}

	/** Installs the package the way a person does, in a repository of its own, and runs a host with it. */
	static function installed(file:String):String {
		var root:String = Sys.getCwd();
		var archive:String = FileSystem.absolutePath(file);
		var host:String = Path.join([root, 'test/release']);

		Sys.setCwd(DIR);
		var out:String = run('haxelib', ['newrepo', '--quiet']) + run('haxelib', ['install', archive, '--quiet', '--always']) + run('haxe', ['-lib', 'hxscript', '-cp', host, '-D', 'hxscript_bridge_types=Greeter', '-main', 'Host', '--interp']);
		Sys.setCwd(root);
		return out;
	}

	/** The first section is that of the version to come. @return That version. */
	static function changelog():Null<String> {
		var current:String = Json.parse(File.getContent('haxelib.json')).version;
		var heading:EReg = ~/^## (.*)$/m;

		if (!heading.match(File.getContent('CHANGELOG.md').replace('\r', ''))) {
			problems.push('CHANGELOG.md has no section');
			return null;
		}

		var named:String = heading.matched(1).trim();
		var section:String = heading.matchedRight();
		var next:Int = section.indexOf('\n## ');

		if ((next < 0 ? section : section.substring(0, next)).trim() == '')
			problems.push('the section $named of CHANGELOG.md is empty');

		var parts:Array<Int> = [for (part in current.split('.')) Std.parseInt(part)];
		var steps:Array<String> = [
			'${parts[0]}.${parts[1]}.${parts[2] + 1}',
			'${parts[0]}.${parts[1] + 1}.0',
			'${parts[0] + 1}.0.0'
		];
		var bump:Int = steps.indexOf(named);

		if (bump < 0) {
			problems.push('CHANGELOG.md starts with $named. After $current it has to be the version to release: ${steps.join(', ')}');
			return null;
		}

		return '$named (${['patch', 'minor', 'major'][bump]})';
	}

	static function leftOut(name:String):Bool {
		if (!without.contains(name))
			return false;

		if (!used.contains(name))
			used.push(name);

		return true;
	}

	static function run(command:String, args:Array<String>):String {
		var process:Process = new Process(command, args);
		var out:String = process.stdout.readAll().toString() + process.stderr.readAll().toString();
		process.exitCode();
		process.close();
		return out;
	}

	static function clear(path:String):Void {
		if (!FileSystem.exists(path))
			return;

		if (!FileSystem.isDirectory(path)) {
			FileSystem.deleteFile(path);
			return;
		}

		for (name in FileSystem.readDirectory(path))
			clear('$path/$name');

		FileSystem.deleteDirectory(path);
	}
}
