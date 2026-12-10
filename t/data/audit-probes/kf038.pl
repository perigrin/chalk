my %h = (a => 'ab'); for my $e (values %h) { vec($e, 0, 8) = 81; print "[$e $h{a}]" } print "[$h{a}]\n";
