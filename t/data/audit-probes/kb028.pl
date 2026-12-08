my %h = (a => 1, b => 2); my $d = delete $h{a}; print $d, (exists $h{a} ? 'y' : 'n'), scalar(keys %h), "\n";
