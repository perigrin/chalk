my $memo = do { my %c; sub { my $n = shift; $c{$n} //= do { print "c$n;"; $n * $n } } }; print $memo->(3), $memo->(3), $memo->(4), "\n";
