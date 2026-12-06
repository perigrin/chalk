sub f { "f" } sub c { f() } { no warnings; local *f = sub { "L" }; print c() } print c(), "\n";
