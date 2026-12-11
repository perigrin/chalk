my %h = (ab => 1); my @a = ('ab', 'cd'); for my $e (@a) { print exists $h{$e} ? 'y' : 'n'; $e .= '!'; print "[$e]" } print "[@a]\n";
