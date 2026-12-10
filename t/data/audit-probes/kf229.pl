my %h = (a => 'ab'); my %c = %h; for (values %c) { s/a/A/ } print "[$h{a}][$c{a}]\n";
