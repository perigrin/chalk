my %h = (a => 'x'); for (each %h) { $_ .= '!'; print "[$_]" } print "[$h{a}]\n";
