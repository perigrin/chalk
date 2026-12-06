sub f { my ($x, @r) = @_; my ($y, %o) = @r; "$x$y" . join("", sort keys %o) } print f(1, 2, k => 3, j => 4), "\n";
