my $r = [1, 2]; sub c { $_++ for @$r; "c" } for my $e (@$r, c()) { print "$e," } print "\n";
