our $x = 1; sub rd { $x } sub t1 { local $x = 2; rd() } sub t2 { my $x = 3; rd() } print rd(), t1(), t2(), rd(), "\n";
