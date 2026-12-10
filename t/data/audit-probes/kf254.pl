my $x = 'ab'; sub f { $x } for my $e (f()) { $e .= '!'; print "[$e]" } print "[$x]\n";
