my @c; for my $i (1 .. 3) { push @c, \$i } print join(',', map { $$_ } @c), "\n";
