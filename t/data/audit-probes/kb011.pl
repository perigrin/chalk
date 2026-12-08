our $k = 0; my @seen; for my $i (1 .. 4) { next if $i == 2; $k = $i; push @seen, $k } print "@seen $k\n";
