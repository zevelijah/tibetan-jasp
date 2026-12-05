**A minimal Tibetan JASP fork is feasible.** I recommend keeping JASP’s desktop interface and bundled local R engine, shipping only basic analyses, and reusing the Tibetan translations already upstream.

I’m interpreting “no extra R services” as **no R server, separate R installation, or user-managed packages**. Removing R entirely would require replacing JASP’s analysis backend: its modules are R packages with QML interfaces. [Module architecture](https://github.com/jasp-stats/jasp-desktop/blob/development/Docs/development/jasp-module-structure.md)

**The Tibetan translations are available on GitHub**, under language code `bo`. I checked the current repositories on November 12, 2026:

- **Desktop interface:** [Tibetan source catalog](https://github.com/jasp-stats/jasp-desktop/blob/development/Desktop/po/jaspDesktop-bo.po) and a [compiled translation file](https://github.com/jasp-stats/jasp-desktop/blob/development/Resources/Translations/jaspDesktop-bo.qm).
- **Descriptive statistics:** [interface translations](https://github.com/jasp-stats/jaspDescriptives/blob/master/po/QML-bo.po) and [results translations](https://github.com/jasp-stats/jaspDescriptives/blob/master/po/R-bo.po).
- **Other basic analyses:** Tibetan catalogs exist in [T-tests](https://github.com/jasp-stats/jaspTTests/tree/master/po), [ANOVA](https://github.com/jasp-stats/jaspAnova/tree/master/po), [regression](https://github.com/jasp-stats/jaspRegression/tree/master/po), and [frequencies](https://github.com/jasp-stats/jaspFrequencies/tree/master/po).
- **Shared graph text:** [Tibetan graph translations](https://github.com/jasp-stats/jaspGraphs/blob/master/po/R-bo.po).

**These files are a starting point, not a complete Tibetan release.** The desktop and analysis interfaces contain Tibetan text, but there are empty translations and entries marked `fuzzy`, meaning they need review. For example, the Descriptives results catalog still has empty entries for “Mean,” “Std. Deviation,” and several graph titles. File presence alone does not establish usable coverage.

The plan I would follow is:

1. **Define a small first release.** Include CSV import, basic data editing, saving projects, descriptive statistics, frequency tables, histograms, boxplots, bar charts, and scatterplots. Add classical T-tests, correlations, basic linear regression, one-way ANOVA, and chi-square tests as the intended introductory statistics set.

2. **Build an unchanged upstream baseline first.** Choose a stable release and pin compatible desktop and module revisions. Produce an installer for the first target operating system before trimming features. This establishes that subsequent failures come from our changes.

3. **Create a minimal module distribution.** Restrict the shipped module list to the required basic modules, then simplify their menus to expose the selected analyses. JASP already maintains a [module configuration file](https://github.com/jasp-stats/jasp-desktop/blob/development/Modules/modules-settings.json). Remove access to advanced modules, module installation, the R console, AI features, and online integrations from the intended minimal interface.

4. **Bundle the runtime and dependencies for offline use.** Keep the local analysis engine and required R packages inside the distribution. First reduce the visible feature set; then prune unused code and packages where worthwhile. Merely hiding analyses will not substantially shrink every dependency: [Descriptives currently imports](https://github.com/jasp-stats/jaspDescriptives/blob/master/DESCRIPTION) T-tests and packages supporting more advanced plotting.

5. **Complete Tibetan for the retained workflows.** Reuse upstream catalogs, review fuzzy entries, translate missing results labels and errors, and retain English fallback. Preserve existing translation contexts to avoid breaking matches. Use JASP’s existing `.po` → `.qm`/`.mo` process and contribute improvements through its [translation workflow](https://github.com/jasp-stats/jasp-desktop/blob/development/Docs/development/jasp-guideline-translators.md).

6. **Validate Tibetan rendering and statistical results.** Test Tibetan fonts and stacked characters in controls, tables, graph axes, legends, and exported images/PDFs. Compare results against upstream on fixed datasets, and test installation and analysis on a clean machine without R or network access.

7. **Keep the fork maintainable.** Put feature selection and branding in a small set of changes, pin dependencies, automate installers, and preserve upstream notices and applicable licenses. Avoid rewriting the engine or results viewer.

**The first milestone should be an offline installer that imports a CSV, displays the Tibetan interface, computes descriptive statistics, draws a histogram and scatterplot with Tibetan labels, and saves and reopens the project.** That validates the runtime, translations, and font rendering before expanding the analysis set.

---

Use a **monorepo**: keep JASP Desktop at the root and bring the selected analysis repositories into a `modules/` directory using **Git subtrees**.

Subtrees copy the source into your repository, so contributors can clone everything normally. They also let you pull future updates from the original repositories.

A suggested layout:

```text
tibetan-jasp/
├── Desktop/                 # Existing JASP desktop source
├── Engine/
├── Resources/
├── Tools/
├── Modules/                 # Existing module build configuration
├── modules/                 # Imported analysis repositories
│   ├── jaspDescriptives/
│   ├── jaspTTests/
│   ├── jaspRegression/
│   ├── jaspAnova/
│   └── jaspFrequencies/
├── packaging/
└── upstream-versions.json   # Record imported revisions
```

Keep each module’s existing structure, including its Tibetan `po/` translation files. There’s no need to merge all translations into one catalog.

The migration would be:

1. **Fork `jasp-desktop` and choose a stable baseline.**
2. **Import selected modules as subtrees**, pinned to compatible commits. For example:

    ```bash
    git subtree add \
      --prefix=modules/jaspDescriptives \
      https://github.com/jasp-stats/jaspDescriptives.git \
      <compatible-commit> \
      --squash
    ```

3. **Change the build to package these local module sources.** This is the essential integration work: importing the directories alone won’t make Desktop use them. The installer must bundle your local modules rather than download upstream versions.
4. **Include the required shared JASP packages**, such as `jaspBase` and `jaspGraphs`, where you need their source under your control. Keep ordinary third-party R libraries as pinned build dependencies rather than copying every library into the repository.
5. **Trim features and complete translations in place.** Each module remains a distinct R package, but changes across the desktop and modules can be committed together.
6. **Record upstream revisions and periodically import updates.** Preserve each imported project’s license and attribution files.

One detail to handle separately: Desktop already uses Git submodules for some supporting repositories. For a fully self-contained source checkout, convert those required submodules into vendored directories or subtrees too, and adjust the build accordingly.

**My recommendation is one repository containing Desktop, selected modules, and required JASP-owned support packages—with a pinned dependency environment and one installer build.** That centralizes your work while preserving the boundaries that JASP’s build and translation systems expect.
