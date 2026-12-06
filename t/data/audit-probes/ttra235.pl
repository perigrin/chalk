my %h = (a => 1); sub c { $h{a} = 9; "c" } for my $e (@h{"a"}, c()) { print "$e," } print "\n";
