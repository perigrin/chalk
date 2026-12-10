my %h = (a => 1, b => 2); my @k = grep { delete $h{$_} } sort keys %h; print "@k ", scalar(keys %h), "\n";
