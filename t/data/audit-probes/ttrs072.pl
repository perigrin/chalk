my %h = (a => 1, b => 2); sub set { $_[0] = 9 } set(@h{sort keys %h}); print join(",", map { $h{$_} } sort keys %h), "\n";
