my @w = ([1, 2], [3]); my @out; while (my $e = shift @w) { push @out, $e->@* } print "@out\n";
