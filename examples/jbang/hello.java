///usr/bin/env jbang "$0" "$@" ; exit $?
//DEPS info.picocli:picocli:4.7.0
//DEPS com.google.guava:guava:32.0.0-jre, org.slf4j:slf4j-simple:2.0.0

import picocli.CommandLine;

class hello {
    public static void main(String... args) {
        System.exit(new CommandLine(new Object()).execute(args));
    }
}
