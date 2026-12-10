my %h = (a => 'ab'); my @o = map { s/a/A/; $_ } values %h; print "[@o][$h{a}]\n";
