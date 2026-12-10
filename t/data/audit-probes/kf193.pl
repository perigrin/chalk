my %h = (a => 'ab'); my @o = map { $_ .= '!'; $_ } values %h; print "[@o][$h{a}]\n";
