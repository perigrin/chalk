my @a = (1, 2); my @b = map { my $o = $_; $_ = 0; $o } @a; print "[@b][@a]\n";
