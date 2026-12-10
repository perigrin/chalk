my %h = (a => 'ab'); sub f { return values %h } for my $e (f()) { $e .= '!'; print "[$e]" } print "[$h{a}]\n";
