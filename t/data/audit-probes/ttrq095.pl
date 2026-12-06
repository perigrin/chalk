my @subs; for (1 .. 3) { my $j = $_; push @subs, sub { $j } } print join(",", map { $_->() } @subs), "\n";
