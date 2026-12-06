my $gen = do { my @q = (1, 2, 3); sub { shift @q } }; my @got; while (defined(my $v = $gen->())) { push @got, $v } print "@got\n";
