my %h = (a => 'ab'); for my $e (values %h) { $e = sprintf '%s!', $e; print "[$e]" } print "[$h{a}]\n";
