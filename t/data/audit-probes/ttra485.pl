my $r = [1, 2]; sub c { push @$r, 9; "c" } for my $e (@$r, c()) { print "$e," } print "\n";
