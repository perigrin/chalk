my @subs; my $i; for ($i = 0; $i < 3; $i++) { push @subs, sub { $i } } print join(",", map { $_->() } @subs), "\n";
