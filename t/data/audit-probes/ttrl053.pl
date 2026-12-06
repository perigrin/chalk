$SIG{__WARN__} = sub { print "W1:$_[0]" }; { local $SIG{__WARN__} = sub { print "W2:$_[0]" }; warn "a\n" } warn "b\n";
