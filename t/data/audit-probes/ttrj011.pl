my %h = (a => 1, b => 2); my %inv = reverse %h; for my $k (sort keys %inv) { print "$k:$inv{$k};" } print exists $inv{1} ? "e" : "n", "\n";
