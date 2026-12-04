sub mk { my $n = shift; sub { $n += shift // 1 } } my $a = mk(10); my $b = mk(100); $a->(); $a->(5); $b->(); print $a->(0), " ", $b->(0), "\n";
