sub f { my @c = @_; undef @_; scalar(@c) } print f(1, 2), "\n";
