# Preparation before step one

No new statistical features are needed. This is a source inspection and upstream inventory, not a successful runtime test: this checkout has no configured build or installed module bundles.

## Existing Desktop features

CSV import, data editing, and saving/reopening `.jasp` projects already have implementations in Desktop. Relevant sources include `Desktop/data/importers/csvimporter.cpp`, `Desktop/qquick/datasetview.cpp`, and `Desktop/data/exporters/jaspexporter.cpp` / `Desktop/data/importers/jaspimporter.cpp`. Validate them when the baseline build is available; do not reimplement them.

## Module acquisition list

Checked against upstream GitHub sources on 2026-12-05. All five modules are already in `Modules/modules-settings.json` under `common`, and their source trees are now imported under `module-sources/` (see `upstream-versions.json`). An installed JASP can obtain them as bundles; absence of local source does not mean the feature is absent upstream.

| Step-one feature | Repository to acquire | Upstream evidence |
| --- | --- | --- |
| Descriptive statistics, frequency tables, histograms, boxplots, bar charts, scatterplots | [jaspDescriptives](https://github.com/jasp-stats/jaspDescriptives) | [Descriptives.qml](https://github.com/jasp-stats/jaspDescriptives/blob/master/inst/qml/Descriptives.qml): frequency tables, distribution plots, categorical frequency plots, boxplots, scatterplots |
| Classical one-sample, paired, independent T-tests | [jaspTTests](https://github.com/jasp-stats/jaspTTests) | [Description.qml](https://github.com/jasp-stats/jaspTTests/blob/master/inst/Description.qml) |
| Correlations and basic linear regression | [jaspRegression](https://github.com/jasp-stats/jaspRegression) | [Description.qml](https://github.com/jasp-stats/jaspRegression/blob/master/inst/Description.qml) |
| One-way ANOVA | [jaspAnova](https://github.com/jasp-stats/jaspAnova) | [Description.qml](https://github.com/jasp-stats/jaspAnova/blob/master/inst/Description.qml): classical ANOVA |
| Chi-square tests | [jaspFrequencies](https://github.com/jasp-stats/jaspFrequencies) | [ContingencyTables.qml](https://github.com/jasp-stats/jaspFrequencies/blob/master/inst/qml/ContingencyTables.qml) |

Please acquire these five repositories into your modules tree. Do not implement replacements. Pin compatible revisions after selecting the Desktop baseline; current upstream heads are not yet certified compatible with this checkout.

## Keep module sources in the monorepo and receive upstream updates

Use Git subtrees if the module files should be ordinary tracked files in the parent repository. A plain nested `git clone` does not accomplish this. With subtrees, contributors clone the parent normally; upstream updates are explicit imports and may require resolving conflicts with local changes.

Use a case-distinct path such as `module-sources/`, rather than `modules/` alongside the existing `Modules/`: those two names collide on typical macOS and Windows filesystems.

`git subtree` is installed at `~/.local/bin/git-subtree`, from Git v2.56.1. All five local clones have been imported with `--squash` at their current HEAD revisions. The imported file trees were verified against the originals. For additional imports, use this pattern, replacing the revision placeholder with an actual compatible commit:

```bash
git subtree add --prefix=module-sources/jaspDescriptives https://github.com/jasp-stats/jaspDescriptives.git <compatible-commit> --squash
```

Later, import a reviewed upstream revision:

```bash
git subtree pull --prefix=module-sources/jaspDescriptives https://github.com/jasp-stats/jaspDescriptives.git <new-compatible-commit> --squash
```

Repeat for the other four repositories. Record imported revisions and retain licenses. All five imports are complete; the original sibling clones were left unchanged. Build/runtime compatibility remains to be validated.

If separate clones are preferable for initial inspection, clone into an external modules tree first; import into the monorepo later with subtrees. Git submodules are another option, but keep separate repository histories and require recursive cloning rather than storing all module source directly in the parent.

The existing build already offers `LOCAL_MODULES_BUILD`, `LOCAL_MODULES_ROOT`, and `LOCAL_MODULES_TO_BUILD` in `Tools/CMake/JASP.cmake`. The corresponding `ModulesBuild` target compiles local modules through `Tools/local-build-modules.R.in`. Acquiring source alone does not guarantee that the installer uses those modules; verify bundle selection and packaging during the baseline/distribution steps. No build configuration was changed here.

Shared JASP packages such as `jaspGraphs`, and existing support submodules such as `Engine/jaspBase`, are dependency work for the pinned baseline, not additional step-one analysis modules.

## Tibetan default

The default `preferredLanguage` is now `bo`. Existing saved or administrator-forced preferences continue to take precedence. Tibetan remains selectable and marked incomplete through the existing `bo: false` entry in `LanguageModel`; that flag describes completeness, not permission to select it.

Keep the internal English source/fallback locale: it is used to decide when translators must be loaded and to preserve deterministic test output. Changing that locale to Tibetan would bypass the Tibetan translation-loading path. Translation contents and completeness flags were not modified.
