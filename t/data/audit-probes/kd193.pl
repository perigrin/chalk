my %h = (a => 1); my $r = \%h; my %c = (%$r, b => 2); $c{a} = 5; print "$h{a} ", join(',', sort keys %c), "\n";
