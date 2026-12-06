package com.example;

import rife.bld.Project;

import java.util.List;

import static rife.bld.dependencies.Repository.*;
import static rife.bld.dependencies.Scope.*;

// bld: jvmup reads the dependencies declared in this build class without
// compiling or running it.
public class AppBuild extends Project {
    public AppBuild() {
        pkg = "com.example";
        name = "app";
        mainClass = "com.example.App";
        version = version(0, 1, 0);

        repositories = List.of(MAVEN_CENTRAL, RIFE2_RELEASES);
        scope(compile)
            .include(dependency("com.uwyn.rife2", "rife2", version(1, 6, 0)))
            .include(dependency("com.google.guava:guava:32.0.0-jre"));
        scope(test)
            .include(dependency("org.junit.jupiter", "junit-jupiter", version(5, 9, 0)));
    }

    public static void main(String[] args) {
        new AppBuild().start(args);
    }
}
