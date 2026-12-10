my %h = (a => 'ab'); for (values %h) { $_ .= '!'; tr/a/A/; print "[$_]" } print "[$h{a}]\n";
