my @v; for my $i (1 .. 3) { push @v, { i => $i, sq => $i * $i } } print join(",", map { "$_->{i}:$_->{sq}" } @v), "\n";
