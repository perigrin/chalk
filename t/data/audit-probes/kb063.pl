my $ok = eval { die "z\n"; 1 } || do { print "caught $@"; 0 }; print "ok=$ok\n";
