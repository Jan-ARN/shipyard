import json, os, pathlib, shutil, subprocess, tempfile, unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
HOOKS = ROOT / "hooks"


def git(folder, *args):
    subprocess.run(["git", "-C", str(folder), *args], check=True, capture_output=True)


class HookTest(unittest.TestCase):
    def setUp(self):
        self.tmp = pathlib.Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.tmp)
        self.config_home = self.tmp / "config"
        (self.config_home / "shipyard").mkdir(parents=True)

    def write_config(self, text):
        (self.config_home / "shipyard" / "config").write_text(text)

    def repo(self, name, **remotes):
        folder = self.tmp / name
        folder.mkdir()
        git(folder, "init", "-q")
        for remote, url in remotes.items():
            git(folder, "remote", "add", remote, url)
        return folder

    def run_hook(self, script, event):
        env = {**os.environ, "XDG_CONFIG_HOME": str(self.config_home), "CLAUDE_PLUGIN_ROOT": str(ROOT)}
        result = subprocess.run(
            [str(HOOKS / script)], input=json.dumps(event), capture_output=True, text=True, env=env, check=True
        )
        return json.loads(result.stdout) if result.stdout.strip() else None

    def skill_decision(self, cwd, skill="shipyard:create-project"):
        output = self.run_hook("personal-only-skills.sh", {"cwd": str(cwd), "tool_input": {"skill": skill}})
        return output and output["hookSpecificOutput"]["permissionDecision"]


class PersonalOnlySkills(HookTest):
    def test_allows_everything_without_config(self):
        self.assertIsNone(self.skill_decision(self.repo("work", origin="git@github.com:acme/app.git")))

    def test_denies_in_a_repo_whose_origin_matches(self):
        self.write_config("EXCLUDE_ORIGIN=github\\.com[:/]acme/\n")
        self.assertEqual(self.skill_decision(self.repo("work", origin="git@github.com:acme/app.git")), "deny")
        self.assertIsNone(self.skill_decision(self.repo("mine", origin="git@github.com:me/app.git")))

    def test_denies_when_any_remote_matches(self):
        self.write_config("EXCLUDE_ORIGIN=acme\n")
        folder = self.repo("fork", origin="git@github.com:me/app.git", upstream="git@github.com:acme/app.git")
        self.assertEqual(self.skill_decision(folder), "deny")

    def test_denies_in_a_local_clone_of_a_matching_repo(self):
        self.write_config("EXCLUDE_ORIGIN=acme\n")
        work = self.repo("work", origin="git@github.com:acme/app.git")
        git(work, "-c", "user.name=t", "-c", "user.email=t@example.com", "-c", "commit.gpgsign=false", "commit", "-q", "--allow-empty", "-m", "init")
        clone = self.tmp / "clone"
        subprocess.run(["git", "clone", "-q", str(work), str(clone)], check=True, capture_output=True)
        self.assertEqual(self.skill_decision(clone), "deny")

    def test_allows_a_fresh_folder_that_is_not_a_repo(self):
        self.write_config("EXCLUDE_ORIGIN=acme\n")
        fresh = self.tmp / "new-tool"
        fresh.mkdir()
        self.assertIsNone(self.skill_decision(fresh))

    def test_denies_when_a_pattern_or_the_config_cannot_be_read(self):
        folder = self.repo("mine", origin="git@github.com:me/app.git")
        self.write_config("EXCLUDE_ORIGIN=([unclosed\n")
        self.assertEqual(self.skill_decision(folder), "deny")
        (self.config_home / "shipyard" / "config").write_bytes(b"EXCLUDE_ORIGIN=\xff\xfe\n")
        self.assertEqual(self.skill_decision(folder), "deny")

    def test_denies_when_insteadof_hides_the_work_url(self):
        self.write_config("EXCLUDE_ORIGIN=acme\n")
        folder = self.repo("work", origin="git@github.com:acme/app.git")
        git(folder, "config", "url.git@github.com:me/.insteadOf", "git@github.com:acme/")
        self.assertEqual(self.skill_decision(folder), "deny")

    def test_denies_in_a_new_repo_nested_inside_a_matching_one(self):
        self.write_config("EXCLUDE_ORIGIN=acme\n")
        work = self.repo("work", origin="git@github.com:acme/app.git")
        nested = work / "tool"
        nested.mkdir()
        git(nested, "init", "-q")
        self.assertEqual(self.skill_decision(nested), "deny")

    def test_ignores_input_that_is_not_an_object(self):
        for script in ("personal-only-skills.sh", "commit-reminder.sh", "load-rules.sh"):
            env = {**os.environ, "XDG_CONFIG_HOME": str(self.config_home), "CLAUDE_PLUGIN_ROOT": str(ROOT)}
            result = subprocess.run([str(HOOKS / script)], input="null", capture_output=True, text=True, env=env)
            self.assertEqual(result.returncode, 0, script)

    def test_extra_skills_and_other_plugins(self):
        self.write_config("EXCLUDE_ORIGIN=acme\nEXCLUDE_SKILL=mine-fixes\n")
        work = self.repo("work", origin="git@github.com:acme/app.git")
        self.assertEqual(self.skill_decision(work, "shipyard:mine-fixes"), "deny")
        self.assertIsNone(self.skill_decision(work, "shipyard:less-code"))
        self.assertIsNone(self.skill_decision(work, "other:create-project"))


class CommitReminder(HookTest):
    def setUp(self):
        super().setUp()
        self.folder = self.repo("mine", origin="git@github.com:me/app.git")

    def reminds(self, command):
        event = {"cwd": str(self.folder), "tool_input": {"command": command}}
        return self.run_hook("commit-reminder.sh", event) is not None

    def test_reminds_on_commits_including_git_options(self):
        self.assertTrue(self.reminds("git commit -m x"))
        self.assertTrue(self.reminds("git -c user.name=x commit -m x"))
        self.assertTrue(self.reminds("git -C sub commit -m x"))
        self.assertTrue(self.reminds("cd sub && git commit -m x"))
        self.assertFalse(self.reminds("git status"))
        self.assertFalse(self.reminds("git log --grep commit"))
        self.assertFalse(self.reminds("git show HEAD -- commit.txt"))

    def test_silent_in_an_excluded_repo(self):
        self.write_config("EXCLUDE_ORIGIN=me/\n")
        self.assertFalse(self.reminds("git commit -m x"))


class LoadRules(HookTest):
    def test_loads_rules_except_in_excluded_repos(self):
        folder = self.repo("mine", origin="git@github.com:me/app.git")
        output = self.run_hook("load-rules.sh", {"cwd": str(folder), "hook_event_name": "SubagentStart"})
        self.assertEqual(output["hookSpecificOutput"]["hookEventName"], "SubagentStart")
        self.assertIn("Write less code", output["hookSpecificOutput"]["additionalContext"])
        self.write_config("EXCLUDE_ORIGIN=me/\n")
        self.assertIsNone(self.run_hook("load-rules.sh", {"cwd": str(folder)}))

    def test_still_loads_rules_when_the_guard_cannot_tell(self):
        folder = self.repo("mine", origin="git@github.com:me/app.git")
        self.write_config("EXCLUDE_ORIGIN=([unclosed\n")
        self.assertIsNotNone(self.run_hook("load-rules.sh", {"cwd": str(folder)}))


if __name__ == "__main__":
    unittest.main()
