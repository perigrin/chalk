my %h = (a => 'ab', b => 'cd'); for my $e (%h{'a'}) { $e .= '!'; print "[$e]" } print "[$h{a}]\n";
