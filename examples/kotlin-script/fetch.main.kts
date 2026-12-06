#!/usr/bin/env kotlin
@file:Repository("https://repo.maven.apache.org/maven2/")
@file:DependsOn("com.squareup.okhttp3:okhttp:4.11.0")
@file:DependsOn("org.jetbrains.kotlinx:kotlinx-serialization-json:1.5.0")

import okhttp3.OkHttpClient

println(OkHttpClient())
