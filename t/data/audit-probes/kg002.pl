my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; print defined(builtin::blessed($e)) ? 1 : 0, defined(builtin::reftype($e)) ? 1 : 0; print "[$e]" } print "[@a]\n";
