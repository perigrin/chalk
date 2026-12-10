my @a = ('ab', 'cd'); for my $e (@a) { my @b = ($e); $b[0] .= '!'; print "[$e]" } print "[@a]\n";
