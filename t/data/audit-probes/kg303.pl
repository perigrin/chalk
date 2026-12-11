my %h = (a => 'x'); for my $e (each %h) { $e .= '!'; print "[$e]" } print "[$h{a}]\n";
