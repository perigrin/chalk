sub f { my @c = @_; @_ = (); scalar(@c) . scalar(@_) } print f(1, 2), "\n";
