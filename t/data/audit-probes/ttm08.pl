local $SIG{__WARN__} = sub { print "W:$_[0]" }; warn "one\n"; warn "two", "\n"; my $x = eval { warn "in eval\n"; 5 }; print "$x\n";
