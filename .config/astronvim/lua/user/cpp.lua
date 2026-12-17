-- F6 运行和 DAP 调试共用编译器与语言标准。
return {
  c = { compiler = "gcc", standard = "-std=c17" },
  cpp = { compiler = "g++", standard = "-std=c++20" },
}
