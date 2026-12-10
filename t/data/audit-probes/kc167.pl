my %h = (a => 'x', b => 'y'); my @o; for my $k (sort keys %h) { (my $n = $h{$k}) .= '::'; push @o, $n } print "@o $h{a}$h{b}\n";
