my @q = ([1]); my $i = 0; while (my $e = shift @q) { push @q, [ $e->[0] + 1 ] if $e->[0] < 3; $i += $e->[0] } print "$i\n";
