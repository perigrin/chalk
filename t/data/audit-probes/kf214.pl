my %h = (a => 'ab'); for (keys %h) { s/a/A/; print "[$_]" } print "[", join(',', keys %h), "]\n";
