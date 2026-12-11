my @a = ('ab', 'cd'); for my $e (@a) { print defined(builtin::blessed($e)) ? 1 : 0, defined(builtin::reftype($e)) ? 1 : 0; $e .= '!'; print "[$e]" } print "[@a]\n";
