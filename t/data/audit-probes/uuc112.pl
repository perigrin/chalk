sub f { wantarray ? "l" : "s" } sub inner { unless ($_[0]) { f() } else { 0 } } my @a = inner(0); my $s = inner(0); print "@a$s\n";
