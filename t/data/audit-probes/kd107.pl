sub f { wantarray ? 'L' : defined wantarray ? 'S' : 'V' } sub g { return f() } my $s = g(); my @l = g(); print "$s @l\n";
