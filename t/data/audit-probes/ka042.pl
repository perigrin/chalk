my $c = sub { join "-", @_ }; sub w { &$c } print w(1, 2), " ", &$c(3), " ", $c->(4, 5), "\n";
