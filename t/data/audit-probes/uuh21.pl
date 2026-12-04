use v5.38; sub f($x //= die "need x\n") { $x } say eval { f(undef) } // "died"; say eval { f(0) } // "died";
