sub f { my @c = @_; @_ = (9); "@c|@_" } print f(1, 2), "\n";
