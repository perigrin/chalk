my %h = (a => 1); sub c { $h{a} = 9; "c" } for my $e (values %h, c()) { print "$e," } print "\n";
