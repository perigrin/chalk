sub g { return wantarray ? (1, 2) : [3] } my $x = g(); my @y = g(); print "$x->[0] @y\n";
