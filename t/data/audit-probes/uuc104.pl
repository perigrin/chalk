sub f { wantarray ? "l" : "s" } sub inner { return (f(), f())[1] } my @a = inner(); my $s = inner(); print "@a$s\n";
