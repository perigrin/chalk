sub f { wantarray ? "l" : "s" } sub inner { eval { f() } } my @a = inner(0); my $s = inner(0); print "@a$s\n";
