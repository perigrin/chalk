my %h = (a => 'ab'); for (values %h) { s/a/A/; print "[$_]" } print "[$h{a}]\n";
