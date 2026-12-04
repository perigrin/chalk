sub f { wantarray ? "l" : "s" } sub inner { $_[0] ? f() : f() } my @a = inner(1); my $s = inner(0); print "@a$s\n";
