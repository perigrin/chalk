my @a = ('-', '+'); for my $e (@a) { print join($e, @a); $e .= '!'; print "[$e]" } print "[@a]\n";
