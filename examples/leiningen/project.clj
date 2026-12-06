;; Leiningen: jvmup reads this file without running lein.
(defproject example/app "0.1.0-SNAPSHOT"
  :description "jvmup example"
  :dependencies [[org.clojure/clojure "1.11.1"]
                 [ring/ring-core "1.9.0"]
                 [cheshire "5.11.0"]
                 [org.slf4j/slf4j-api "2.0.0"]]
  :plugins [[lein-ancient "0.7.0"]]
  :profiles {:dev {:dependencies [[nrepl "1.0.0"]]}
             :test {:dependencies [[lambdaisland/kaocha "1.80.1274"]]}}
  :repositories [["jitpack" "https://jitpack.io"]])
