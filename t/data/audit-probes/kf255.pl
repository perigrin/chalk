my $x = 'ab'; sub f :lvalue { $x } for my $e (f()) { $e .= '!'; print "[$e]" } print "[$x]\n";
