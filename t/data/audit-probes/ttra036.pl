my $r = [1, 2]; sub c { $r->[1] = 9; "c" } for my $e (@$r, c()) { print "$e," } print "\n";
