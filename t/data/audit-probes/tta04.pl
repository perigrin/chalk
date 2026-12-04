use v5.38; sub f($x ||= "d", @r) { "$x@r" } say f(0, 1, 2), f("", "a"), f("k", 3), f();
