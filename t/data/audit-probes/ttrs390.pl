sub f { my ($a, $b) = @_; @_ = (); "$a$b" . scalar(@_) } print f(1, 2), "\n";
