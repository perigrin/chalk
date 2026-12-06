my @a = (1, 2); sub c { push @a, 9; "c" } for my $e (@a, c()) { print "$e," } print "\n";
