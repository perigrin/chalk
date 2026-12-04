sub f { wantarray ? "l" : "s" } sub inner { $_[0] && f() } my @a = inner(1); my $s = inner(1); print "@a$s\n";
