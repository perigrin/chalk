my %h; @h{qw(a b c)} = (1, 2, 3); print join(',', map { $h{$_} } sort keys %h), "\n";
