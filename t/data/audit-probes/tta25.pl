use v5.38; sub f($x //= die "no\n") { $x } say eval { f(undef) } // "e:$@", f(1);
