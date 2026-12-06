sub k { return scalar(@_) if @_; "none" } print k(), k(1, 2), "\n";
