local $SIG{__WARN__} = sub { print "W:$_[0]" }; warn "a\n"; warn "b", "c\n";
