sub g { $_[0] .= '!' } my $x = 'ab'; my @o = map { g($_); $_ } lc $x; print "[@o][$x]\n";
