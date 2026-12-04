use v5.38; sub f($x //= return "early") { "late$x" } say f(undef), f(1);
