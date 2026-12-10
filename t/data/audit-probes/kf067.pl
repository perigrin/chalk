my %h = (a => 'ab'); for my $e (values %h) { $e |= '  '; print "[$e]" } print "[$h{a}]\n";
