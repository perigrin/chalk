sub f { my @c = @_; shift; "@c|@_" } print f(1, 2), "\n";
