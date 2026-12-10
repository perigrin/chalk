my %h = (a => 'ab'); for my $e (values %h) { substr($e, 0, 1) = 'Q'; print "[$e $h{a}]" } print "[$h{a}]\n";
