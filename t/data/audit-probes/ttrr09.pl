sub qsort { return @_ if @_ < 2; my $p = shift; (qsort(grep { $_ < $p } @_), $p, qsort(grep { $_ >= $p } @_)) } print join(",", qsort(5, 2, 9, 1, 7, 3, 5)), "\n";
