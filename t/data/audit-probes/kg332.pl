my @a = ('-', '+'); for my $e (@a) { print join($e, 'x', 'y'); $e .= '!'; print "[$e]" } print "[@a]\n";
