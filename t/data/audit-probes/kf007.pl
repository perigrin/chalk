my @a = ('ab', 'cd'); my $c = 1; for my $e ($c ? @a : ()) { $e .= '!'; print "[$e]" } print "[@a]\n";
