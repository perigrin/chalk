sub f { wantarray ? "l" : "s" } sub inner { for (1) { return f() } } my @a = inner(0); my $s = inner(0); print "@a$s\n";
