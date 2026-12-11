my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { print defined(builtin::blessed($e)) ? 1 : 0, defined(builtin::reftype($e)) ? 1 : 0; $e .= '!'; print "[$e]" } print "[@a @b]\n";
