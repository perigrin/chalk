use v5.38; sub f($x, $y = do { $x + 1 }) { $y } my $n = 0; sub g($x = $n++) { $x } g(); g(5); g(); say f(1), $n;
