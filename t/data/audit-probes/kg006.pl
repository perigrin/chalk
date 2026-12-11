sub f { return ('ab', 'cd') } for my $e (f()) { print defined(builtin::blessed($e)) ? 1 : 0, defined(builtin::reftype($e)) ? 1 : 0; $e .= '!'; print "[$e]" } print "\n";
