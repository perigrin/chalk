my @a = (1, 5); sub f { join(",", @_) } print f($a[0], ((@a) = reverse @a)), "\n";
