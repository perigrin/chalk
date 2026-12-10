sub g { $_[0] .= '!' } my %h = (a => 'ab'); for (values %h) { g($_); print "[$_]" } print "[$h{a}]\n";
