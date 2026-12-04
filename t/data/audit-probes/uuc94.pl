sub f { wantarray ? "l" : "s" } my $x = 1; my $v = $x ? f() : 0; my @w = $x ? f() : 0; print "$v@w\n";
