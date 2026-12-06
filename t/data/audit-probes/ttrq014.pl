sub f { 1 } { no warnings; local *f = sub { 2 }; print f() } print f(), "\n";
