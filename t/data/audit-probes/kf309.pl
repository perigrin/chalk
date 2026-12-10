sub g { $_[0] .= '!' } my %h = (a => 'ab'); my @o = map { g($_); $_ } values %h; print "[@o][$h{a}]\n";
