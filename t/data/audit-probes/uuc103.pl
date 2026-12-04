sub f { wantarray ? "l" : "s" } return_test(); sub return_test { my @a = inner(); my $s = inner(); print "@a$s\n" } sub inner { return (f(), f()) }
