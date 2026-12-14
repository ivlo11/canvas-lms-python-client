# Releasing

Releases are GitHub Releases, built by [`release.yml`](../../.github/workflows/release.yml) when a `vX.Y.Z` tag is pushed. The client isn't on PyPI yet; see [Publishing to PyPI](#publishing-to-pypi).

## Versions

The client follows [Semantic Versioning](https://semver.org/), independent of canvas-lms version numbers. It started at `0.1.0`; `1.0.0` is kept for the first PyPI release. While the major version is `0`:

- **Minor** (`0.3.2` → `0.4.0`): the lock file's canvas-lms repository or ref changed, or the generated API changed in any other way (generator, templates, generator config).
- **Patch** (`0.4.0` → `0.4.1`): the generated API is unchanged, for example a fix in `pagination.py` or its tests.

The version is declared in three places that must agree: `version` in `pyproject.toml`, `packageVersion` in `openapi-generator-config.yaml`, and `__version__` in `src/canvas_lms_python_client/__init__.py`, which the generator copies from `packageVersion`. [`scripts/ci/check_version.py vX.Y.Z`](../../scripts/ci/check_version.py) checks all three against a tag.

## Choosing the canvas-lms ref

The client never needs a tag in canvas-lms. Day to day, `canvas_lms.ref` in `generation.lock.yaml` is a full commit SHA on `ivlo11/canvas-lms` `master`. If the fork's API-doc changes are accepted upstream, point the lock at `https://github.com/instructure/canvas-lms.git` and an existing upstream release tag instead; nothing else in the pipeline changes. Either way is a minor bump. [pipeline.md](pipeline.md#moving-the-lock-file) has the steps.

A release's notes record the repository, the ref, the commit it resolved to, and the generator version and digest, so any release can be rebuilt from its inputs.

## Release checklist

1. **Start from a green `main`.** The latest `ci` run on `main` passed, including `spec+drift` and `integration`.
2. **Pick the version** with the rules above.
3. **Set it** in `pyproject.toml` and `openapi-generator-config.yaml`, then regenerate so `__version__` follows: build and start canvas-lms and write the spec as in [pipeline.md](pipeline.md#running-the-jobs-locally), then run `scripts/ci/regenerate.sh canvas.openapi.yaml`. The regeneration should change only the version strings. If the README's install line names a tag, update it.
4. **Check** with `python3 scripts/ci/check_version.py vX.Y.Z`.
5. **Merge** the change into `main` by pull request, and wait for `ci` on `main` to pass.
6. **Tag** the merge commit on `main` and push the tag:

   ```bash
   git tag vX.Y.Z
   ```

   ```bash
   git push origin vX.Y.Z
   ```

7. **Watch the release run.** It goes through these jobs, and creates nothing unless all of them pass:
   1. `version`: checks the tag against the three declared versions and stops before anything is built if they disagree.
   2. `ci`: every CI job (`lint`, `unit`, `build-canvas`, `spec+drift`, `integration`) against the tagged commit.
   3. `build`: `pdm build`, `twine check --strict` on the sdist and wheel, and the release notes from `generation.lock.yaml`.
   4. `github-release`: creates the GitHub Release with the wheel, the sdist and the `canvas.openapi.yaml` that `spec+drift` generated, and reports whether PyPI publishing is on.
   5. `publish-pypi`: skipped unless PyPI publishing is enabled.
8. **Check the release** on GitHub: three assets, notes naming every lock input, and that `pdm add "git+https://github.com/ivlo11/canvas-lms-python-client@vX.Y.Z"` installs.

If a release run fails, fix the cause on `main`, delete the tag (`git push origin :refs/tags/vX.Y.Z` and `git tag -d vX.Y.Z`), and tag the fixed commit. A failed run creates no release, so there is nothing else to remove.

### Dry run

Running the `release` workflow from the Actions tab on a branch (Run workflow) does everything except create the release: it uses `pyproject.toml`'s version as the tag name, runs every check, builds and checks the distributions, and lists the assets and notes in the job summary. Use it to rehearse a release before tagging.

## Publishing to PyPI

Releases go to PyPI only once all of these hold:

1. The GET contract test passes for all four roles, with an empty or fully justified `ci/expected-skips.txt`.
2. A real consumer needs it: the Canvas Home Assistant integration, since Home Assistant requires integration dependencies to be on PyPI and built by CI.
3. The package name `canvas-lms-python-client` (or a chosen alternative) is confirmed available on PyPI.

Until then the `publish-pypi` job is skipped, and `github-release` logs that nothing was sent to PyPI. To turn it on:

1. On PyPI, add a [trusted publisher](https://docs.pypi.org/trusted-publishers/adding-a-publisher/) for the project (a pending publisher if the project doesn't exist yet): owner `ivlo11`, repository `canvas-lms-python-client`, workflow `release.yml`, environment `pypi`.
2. In the repository settings, create the environment `pypi` and add yourself as a required reviewer, so every upload waits for approval.
3. In the repository settings, add the Actions variable `PYPI_PUBLISH` with the value `true`.
4. Release `v1.0.0` with the checklist above. After `github-release`, `publish-pypi` waits for approval, then uploads the same wheel and sdist attached to the GitHub Release, using trusted publishing; no API token is stored anywhere.
