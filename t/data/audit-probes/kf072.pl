my %h = (a => 'ab'); for my $e (values %h) { $e = uc $e; print "[$e]" } print "[$h{a}]\n";
