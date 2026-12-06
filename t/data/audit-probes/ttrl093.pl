our $x = 1; sub f { $x } { local $x = 2; print f() } { local $x; print defined f() ? "d" : "u" } print f(), "\n";
