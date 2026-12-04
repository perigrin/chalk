sub f { wantarray ? "l" : "s" } sub inner { f() if $_[0]; } my @a = inner(1); my $s = inner(1); print "@a$s\n";
