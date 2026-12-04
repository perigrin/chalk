sub f { wantarray ? "l" : "s" } sub inner { my $c = sub { f() }; $c->() } my @a = inner(0); my $s = inner(0); print "@a$s\n";
