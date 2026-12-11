my %h = (ab => 1, cd => 2); my @a = ('ab', 'cd'); for my $e (@a) { print delete $h{$e}; $e .= '!'; print "[$e]" } print "[@a]", scalar(keys %h), "\n";
