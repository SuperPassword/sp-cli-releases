"""Run on a supported host with Python 3, PyYAML and the runner shell tools."""
import os
from pathlib import Path
import subprocess
import tempfile

import yaml


def run(script, env, success=True):
    result = subprocess.run(["sh", "-e", "-c", script], env=env)
    assert (result.returncode == 0) == success


assert subprocess.check_output(["sh", "ci/render-gitlab.sh"]) == Path("ci/gitlab.yml").read_bytes()
action = yaml.safe_load(Path("action.yml").read_text())
step = action["runs"]["steps"][0]
job = yaml.safe_load(Path("ci/gitlab.yml").read_text())[".setup-sp"]
version = action["inputs"]["version"]["default"]
assert version == job["variables"]["SP_SETUP_VERSION"]

with tempfile.TemporaryDirectory(prefix="sp runner ") as tmp:
    root = Path(tmp)
    path, outputs = root / "path", root / "output"
    env = dict(PATH=os.environ["PATH"], GITHUB_ACTION_PATH=str(Path.cwd()),
               RUNNER_TEMP=tmp, GITHUB_PATH=str(path), GITHUB_OUTPUT=str(outputs),
               SP_SETUP_VERSION=version, CI_PROJECT_DIR=tmp, CI_JOB_ID="42")
    run(step["run"], env)
    binary = Path(path.read_text().strip()) / "sp"
    assert outputs.read_text().splitlines() == [f"path={binary}", f"version={version}"]
    run('PATH="$(cat "$GITHUB_PATH"):$PATH"; test "$(sp --version)" = "${SP_SETUP_VERSION#v}"', env)
    before, after = job["before_script"][0], job["after_script"][0]
    run(before + '\ntest "$(sp --version)" = "${SP_SETUP_VERSION#v}"', env)
    run(after, env)
    assert not (root / ".sp-cli-42").exists()
    path.unlink()
    outputs.unlink()
    run(step["run"], dict(env, SP_SETUP_VERSION="v0.invalid"), False)
    # A corrupted download must never execute or get added to PATH.
    fake = root / "curl"
    fake.write_text("""#!/bin/sh
cat > download <<'EOF'
#!/bin/sh
touch "$RUNNER_TEMP/executed"
EOF
""")
    fake.chmod(0o700)
    run(step["run"], dict(env, PATH=tmp + ":" + env["PATH"]), False)
    assert not (root / "executed").exists() and not path.exists() and not outputs.exists()
    assert list(root.glob("sp-cli.*")) == [binary.parent]
    print("Action and GitLab install, version, PATH, cleanup and rejection checks passed")
