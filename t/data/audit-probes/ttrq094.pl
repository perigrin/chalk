my @subs; for my $i (1 .. 3) { push @subs, sub { $i * $_[0] } } print join(",", map { $_->(2) } @subs), "\n";
