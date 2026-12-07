my %h = (a => 1, b => 2); my $n = keys %h; my @k = sort keys %h; delete $h{a}; print "$n @k ", scalar(keys %h), "\n";
