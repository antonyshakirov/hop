"""Exercise remove-dev.sh against a fake Hop Dev in a temporary home."""
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import tempfile
import time
import unittest


SCRIPT = Path(__file__).with_name('remove-dev.sh')
DEV_ID = 'com.antonshakirov.minimo.dev'
FAKE_BINARY = '''#!/bin/zsh
[[ "$1" == "--remove-dev" ]] || exit 1
print "remove-dev: filter extension: ok"
print -r -- "$*" >>"$HOME/calls"
[[ -n "${FAKE_FAIL:-}" ]] && { print "remove-dev: done: failed"; exit 1; }
rm -f "$HOME/Library/Preferences/com.antonshakirov.minimo.dev.plist"
[[ -n "${FAKE_FILTER:-}" && "${2:-}" == "--no-password" ]] && { print "remove-dev: done: filter kept"; exit 0; }
rm -r "$HOP_DEV_APP"
print "remove-dev: done: ok"
'''


class RemoveDevTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory(prefix='hop-remove-dev-test-')
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)
        self.applications = self.home / 'Applications'
        self.prod = self.make_app('Hop.app', 'com.antonshakirov.minimo')
        (self.home / 'Library/Preferences').mkdir(parents=True)
        for name in ('com.antonshakirov.minimo.plist', DEV_ID + '.plist'):
            (self.home / 'Library/Preferences' / name).write_bytes(b'')

    def make_app(self, name, identifier, removal=True):
        app = self.applications / name
        (app / 'Contents/MacOS').mkdir(parents=True)
        info = {'CFBundleIdentifier': identifier}
        if removal:
            info['HopDevRemovalVersion'] = 1
        (app / 'Contents/Info.plist').write_bytes(plistlib.dumps(info))
        binary = app / 'Contents/MacOS/Hop'
        binary.write_text(FAKE_BINARY)
        binary.chmod(0o755)
        return app

    def run_script(self, *args, app=None, **env):
        environment = {'PATH': '/usr/bin:/bin:/usr/sbin:/sbin', 'HOME': str(self.home), 'HOP_DEV_TEST': '1',
                       'HOP_DEV_APP': str(app or self.applications / 'Hop Dev.app'), **env}
        return subprocess.run(['/bin/zsh', str(SCRIPT), *args], env=environment,
                              capture_output=True, text=True, timeout=30)

    def assert_production_untouched(self):
        self.assertTrue((self.prod / 'Contents/MacOS/Hop').exists())
        self.assertTrue((self.home / 'Library/Preferences/com.antonshakirov.minimo.plist').exists())

    def test_removes_dev_app_and_keeps_production(self):
        dev = self.make_app('Hop Dev.app', DEV_ID)
        containers = [self.home / 'Library/Containers' / (name + '.plugin-runtime')
                      for name in (DEV_ID, 'com.antonshakirov.minimo')]
        for container in containers:
            container.mkdir(parents=True)
        result = self.run_script()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual([container.exists() for container in containers], [False, True])
        self.assertIn('remove-dev: Hop Dev removed', result.stdout)
        self.assertFalse(dev.exists())
        self.assertFalse((self.home / 'Library/Preferences' / (DEV_ID + '.plist')).exists())
        self.assert_production_untouched()

    def test_refuses_the_production_app(self):
        result = self.run_script(app=self.prod)
        self.assertEqual(result.returncode, 1)
        self.assertIn('only Hop Dev.app is removed', result.stdout)
        self.assert_production_untouched()

    def test_refuses_a_dev_named_bundle_with_the_production_id(self):
        impostor = self.make_app('Hop Dev.app', 'com.antonshakirov.minimo')
        result = self.run_script()
        self.assertEqual(result.returncode, 1)
        self.assertIn('bundle id is not', result.stdout)
        self.assertTrue(impostor.exists())

    def test_keeps_a_build_without_the_removal_mode(self):
        old = self.make_app('Hop Dev.app', DEV_ID, removal=False)
        result = self.run_script()
        self.assertEqual(result.returncode, 1)
        self.assertIn('predates the removal mode', result.stdout)
        self.assertTrue(old.exists())

    def test_keeps_the_app_when_the_removal_fails(self):
        dev = self.make_app('Hop Dev.app', DEV_ID)
        result = self.run_script(FAKE_FAIL='1')
        self.assertEqual(result.returncode, 1)
        self.assertIn('kept so the removal can be retried', result.stdout)
        self.assertTrue(dev.exists())

    def test_a_failed_idle_removal_waits_a_day(self):
        dev = self.make_app('Hop Dev.app', DEV_ID)
        self.assertEqual(self.run_script('--if-idle', HOP_DEV_IDLE_HOURS='0', FAKE_FAIL='1').returncode, 1)
        self.assertEqual(self.run_script('--if-idle', HOP_DEV_IDLE_HOURS='0').returncode, 0)
        self.assertTrue(dev.exists())
        self.assertEqual(len((self.home / 'calls').read_text().splitlines()), 1)

    def test_only_one_removal_runs(self):
        dev = self.make_app('Hop Dev.app', DEV_ID)
        (self.home / 'Library/Application Support/Hop Dev Cleanup/lock').mkdir(parents=True)
        result = self.run_script()
        self.assertEqual(result.returncode, 1)
        self.assertIn('another removal is running', result.stdout)
        self.assertTrue(dev.exists())

    def test_a_process_that_only_mentions_the_path_survives(self):
        dev = self.make_app('Hop Dev.app', DEV_ID)
        bystander = subprocess.Popen(['/bin/sh', '-c', 'sleep 20; :', str(dev / 'Contents/MacOS/Hop')])
        self.addCleanup(bystander.wait)
        self.addCleanup(bystander.kill)
        self.assertEqual(self.run_script().returncode, 0)
        self.assertIsNone(bystander.poll())

    def test_if_idle_keeps_a_running_build_and_restarts_the_count(self):
        dev = self.make_app('Hop Dev.app', DEV_ID)
        binary = dev / 'Contents/MacOS/Hop'
        shutil.copy('/bin/sleep', binary)
        # WORKAROUND: macOS kills a copied platform binary until it is signed again.
        subprocess.run(['/usr/bin/codesign', '-f', '-s', '-', str(binary)], check=True, capture_output=True)
        running = subprocess.Popen([str(binary), '20'])
        self.addCleanup(running.wait)
        self.addCleanup(running.kill)
        self.assertEqual(self.run_script('--if-idle', HOP_DEV_IDLE_HOURS='0').returncode, 0)
        self.assertIsNone(running.poll())
        self.assertTrue((self.home / 'Library/Application Support' / DEV_ID / 'last-launch').exists())

    def test_nothing_installed_is_fine(self):
        result = self.run_script()
        self.assertEqual(result.returncode, 0)
        self.assertIn('nothing to remove', result.stdout)

    def test_if_idle_keeps_a_recent_build(self):
        dev = self.make_app('Hop Dev.app', DEV_ID)
        result = self.run_script('--if-idle')
        self.assertEqual(result.returncode, 0)
        self.assertTrue(dev.exists())

    def test_if_idle_counts_from_the_last_launch(self):
        dev = self.make_app('Hop Dev.app', DEV_ID)
        old = time.time() - 30 * 3600
        os.utime(dev, (old, old))
        stamp = self.home / 'Library/Application Support' / DEV_ID / 'last-launch'
        stamp.parent.mkdir(parents=True)
        stamp.write_bytes(b'')
        recent = time.time() - 2 * 3600
        os.utime(stamp, (recent, recent))
        self.assertEqual(self.run_script('--if-idle').returncode, 0)
        self.assertTrue(dev.exists())
        os.utime(stamp, (old, old))
        result = self.run_script('--if-idle')
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertIn('idle for 24h', result.stdout)
        self.assertFalse(dev.exists())
        self.assert_production_untouched()

    def test_unattended_modes_never_ask_for_the_password(self):
        for mode in ('--no-password', '--if-idle'):
            self.make_app('Hop Dev.app', DEV_ID)
            self.assertEqual(self.run_script(mode, HOP_DEV_IDLE_HOURS='0').returncode, 0)
        self.make_app('Hop Dev.app', DEV_ID)
        self.assertEqual(self.run_script().returncode, 0)
        self.assertEqual((self.home / 'calls').read_text().splitlines(),
                         ['--remove-dev --no-password'] * 2 + ['--remove-dev'])

    def test_a_kept_filter_keeps_the_app_and_is_not_retried_hourly(self):
        dev = self.make_app('Hop Dev.app', DEV_ID)
        old = time.time() - 30 * 3600
        os.utime(dev, (old, old))
        for _ in range(2):
            result = self.run_script('--if-idle', FAKE_FILTER='1')
            self.assertEqual(result.returncode, 0, result.stdout)
            self.assertTrue(dev.exists())
        self.assertEqual(len((self.home / 'calls').read_text().splitlines()), 1)
        self.assertFalse((self.home / 'Library/Preferences' / (DEV_ID + '.plist')).exists())
        self.assertEqual(self.run_script(FAKE_FILTER='1').returncode, 0)
        self.assertFalse(dev.exists())
        self.assert_production_untouched()

    def test_install_agent_writes_an_hourly_job_once(self):
        result = self.run_script('--install-agent')
        self.assertEqual(result.returncode, 0, result.stderr)
        agent = self.home / 'Library/LaunchAgents' / (DEV_ID + '.cleanup.plist')
        job = plistlib.loads(agent.read_bytes())
        self.assertEqual(job['StartInterval'], 3600)
        self.assertEqual(job['ProgramArguments'][-1], '--if-idle')
        self.assertTrue(Path(job['ProgramArguments'][1]).exists())
        before = agent.stat().st_mtime_ns
        time.sleep(0.01)
        self.assertEqual(self.run_script('--install-agent').returncode, 0)
        self.assertEqual(agent.stat().st_mtime_ns, before)


if __name__ == '__main__':
    unittest.main()
