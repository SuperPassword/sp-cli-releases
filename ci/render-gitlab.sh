#!/bin/sh
# Keep the remote include self-contained. Run from the repository root.
set -eu
cat <<'YAML'
# Generated with sh ci/render-gitlab.sh > ci/gitlab.yml
.setup-sp:
  variables:
    SP_SETUP_VERSION: v0.1.0-preview.1
  before_script:
    - |
      sp_root="${CI_PROJECT_DIR:?}/.sp-cli-${CI_JOB_ID:?}"
      mkdir -m 700 "$sp_root" || exit 1
      sp_setup_install() {
        sh -s -- "$SP_SETUP_VERSION" "$sp_root" <<'SP_INSTALL'
YAML
sed 's/^/      /' ci/install.sh
cat <<'YAML'
      SP_INSTALL
      }
      sp_bin=$(sp_setup_install) || exit 1
      export PATH="$sp_bin:$PATH"
  after_script:
    - |
      sp_root="${CI_PROJECT_DIR:?}/.sp-cli-${CI_JOB_ID:?}"
      for sp_dir in "$sp_root"/sp-cli.????????; do
        if [ -d "$sp_dir" ] && [ ! -L "$sp_dir" ]; then
          if [ -f "$sp_dir/sp" ]; then rm "$sp_dir/sp"; fi
          rmdir "$sp_dir"
        fi
      done
      if [ -d "$sp_root" ]; then rmdir "$sp_root"; fi
YAML
