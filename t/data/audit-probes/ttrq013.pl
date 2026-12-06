sub f { 1 } { no warnings; *f = sub { 2 }; } print f(), "\n";
