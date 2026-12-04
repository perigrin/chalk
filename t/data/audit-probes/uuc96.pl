sub f { wantarray ? "l" : "s" } sub g { my $x = f(); my @y = f(); f() } my $v = g(); my @w = g(); print "$v@w\n";
