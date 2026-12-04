my @c; for my $i (1..3) { push @c, sub { $i * 10 } } my @d; for (my $j = 1; $j <= 3; $j++) { push @d, sub { $j } } print join(",", map { $_->() } @c, @d), "\n";
