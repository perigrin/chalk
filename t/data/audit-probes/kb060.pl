eval { eval { die "in\n" }; print "inner: $@"; die "out\n" }; print "outer: $@";
