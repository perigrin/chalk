my %h = (a => 'ab'); for my $e (values %h) { $e .= '!'; print "[$e $h{a}]" } print "[$h{a}]\n";
