# jvm-dependency-updates-examples

Small example projects for every build tool and language that
[jvmup](https://github.com/frikit/jvm-dependency-updates) supports, in one
place. Each folder declares a few deliberately old dependencies, so `jvmup`
always has updates to report. CI runs `jvmup` on every folder, both the
Homebrew release and the development version from `main`, on each push and
once a week.

## Try it

```sh
brew install frikit/tap/jvmup
git clone https://github.com/frikit/jvm-dependency-updates-examples
cd jvm-dependency-updates-examples
jvmup examples/clojure-deps          # any folder below
./run.sh                              # check them all
```

The sbt, Mill, Maven and Gradle examples need that tool and a JDK 21
installed, because `jvmup` asks the build tool to read the build. Every
other example is read from its files, so `jvmup` alone is enough.

## Examples

| Folder | Build tool | Language | What it shows |
|---|---|---|---|
| [maven-java-multimodule](examples/maven-java-multimodule) | Maven | Java | parent POM, modules, properties, a BOM, plugins, the Maven wrapper |
| [maven-spring-boot](examples/maven-spring-boot) | Maven | Java | Spring Boot parent; versions managed by it |
| [maven-plugin-inputs](examples/maven-plugin-inputs) | Maven | Java | plugin `<dependencies>`, `annotationProcessorPaths`, `.mvn/extensions.xml`, an active profile |
| [gradle-groovy-dsl](examples/gradle-groovy-dsl) | Gradle (Groovy DSL) | Java | `build.gradle`, plugins, the buildscript classpath |
| [gradle-kotlin-dsl](examples/gradle-kotlin-dsl) | Gradle (Kotlin DSL) | Kotlin | subprojects, version catalog, a platform, the Gradle wrapper |
| [gradle-composite](examples/gradle-composite) | Gradle (composite) | Java | included builds (`build-logic`, a library build), `buildSrc`, a dependency built by an included build (unchecked) |
| [gradle-content](examples/gradle-content) | Gradle | Java | repository content filters: `exclusiveContent` for Google's Maven, an `excludeGroup` on Central |
| [gradle-substitution](examples/gradle-substitution) | Gradle | Java | `dependencySubstitution`: a module built by a project (unchecked), a module replaced by another, a version-only rule |
| [gradle-suites](examples/gradle-suites) | Gradle | Java | JVM test suites with `useJUnitJupiter`, `useKotlinTest`, `useSpock`, `useJUnit` and suite dependencies |
| [sbt1-scala2](examples/sbt1-scala2) | sbt 1 | Scala 2.13 | modules, sbt plugins, the sbt version, the scalafmt version |
| [sbt2-scala3](examples/sbt2-scala3) | sbt 2 | Scala 3 | the same on sbt 2 |
| [mill-scala](examples/mill-scala) | Mill | Scala | modules, Mill plugins, the Mill version |
| [mill-java](examples/mill-java) | Mill | Java | a Java module |
| [bazel-bzlmod](examples/bazel-bzlmod) | Bazel (bzlmod) | Java | `maven.install` with a BOM, `maven.artifact`, a string constant |
| [bazel-workspace](examples/bazel-workspace) | Bazel (WORKSPACE) | Java | `maven_install` |
| [pants](examples/pants) | Pants | Java, Scala | `jvm_artifact`, `scala_artifact` with the Scala suffix |
| [please](examples/please) | Please | Java | `maven_jar`, a per-rule repository |
| [buck2](examples/buck2) | Buck2 | Java | `remote_file` with `mvn:` URLs |
| [kotlin-toolchain-amper](examples/kotlin-toolchain-amper) | Kotlin Toolchain (Amper) | Kotlin | `module.yaml`, scopes, a BOM, a catalog reference |
| [bleep](examples/bleep) | Bleep | Scala 3 | projects, templates, the Bleep version |
| [jeka](examples/jeka) | JeKa | Java | `jeka.project.deps` sections, a BOM, a property, the JeKa version |
| [bld](examples/bld) | bld | Java | a Java build class, `version(...)`, the bld version |
| [leiningen](examples/leiningen) | Leiningen | Clojure | dependencies, profiles, plugins, a repository |
| [clojure-deps](examples/clojure-deps) | Clojure CLI | Clojure | `deps.edn`, aliases, Clojars, a git dependency (unchecked) |
| [ant-ivy](examples/ant-ivy) | Ant + Ivy | Java | `ivy.xml`, `ivysettings.xml`, a property, a dynamic revision (unchecked) |
| [ant-maven-resolver](examples/ant-maven-resolver) | Ant + Maven Resolver | Java | `coords` and attribute forms, a property |
| [scala-cli](examples/scala-cli) | scala-cli | Scala 3 | `//> using` directives in two files, a test dependency |
| [jbang](examples/jbang) | JBang | Java | `//DEPS`, several per line, a BOM |
| [kotlin-script](examples/kotlin-script) | Kotlin scripting | Kotlin | `@file:DependsOn`, `@file:Repository` |
| [groovy-grape](examples/groovy-grape) | Groovy Grape | Groovy | `@Grab` forms and `@Grapes` |

## How the check works

`run.sh` runs `jvmup export` on each folder and compares the dependencies
it reads with that folder's `expected.txt`. Each line there is the module,
the coordinate, and how it is checked (`library`, `plugin`, `bom`, `build`,
`language`, `managed` or `unchecked`). It then runs `jvmup check` and fails
on repository errors or dependencies missing from their repositories. It
does not compare the update columns, which change as libraries release new
versions.

* `./run.sh name...` checks some folders only.
* `# since X.Y.Z` in `expected.txt` skips the folder for older `jvmup`
  releases; `--all` runs it anyway.
* A line ending in `  since X.Y.Z` is expected only from that release (and
  with `--all`); a line ending in `  until X.Y.Z` only before that release
  (never with `--all`). Use them for output that changes in a new release.
  `--update` drops these markers, so add them back.
* `./run.sh --update name` rewrites `expected.txt` after a deliberate
  change. Review the diff before committing it.
* `JVMUP=/path/to/jvmup ./run.sh` tests another binary.

## Adding an example

Create `examples/<tool>-<language-or-feature>/`, keep it small, use old
versions, run `./run.sh --update <name>`, check the new `expected.txt`, and
add a row to the table above.

## Licence

[Apache License 2.0](LICENSE).
