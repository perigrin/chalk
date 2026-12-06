my %h = (a => 1, b => 2); sub set { $_[0] = 9 } my @k = ("a"); set(@h{@k}); print join(",", map { $h{$_} } sort keys %h), "\n";
