my @a = ('ab', 'cd'); my @r = map { my $s = sprintf("<%vd>", $_); print $s; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
