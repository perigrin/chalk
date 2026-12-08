sub mk { my $n = shift; return sub { $n += shift } } my $a1 = mk(10); $a1->(1); print $a1->(2), "\n";
