//> using dep com.lihaoyi::upickle:3.1.0

@main def hello(): Unit =
  println(upickle.default.write(Map("cwd" -> os.pwd.toString)))
