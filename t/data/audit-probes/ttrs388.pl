sub f { my @c = @_; push @_, 3; "@c|@_" } print f(1, 2), "\n";
