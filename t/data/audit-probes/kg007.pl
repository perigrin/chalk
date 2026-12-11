my @a = ('ab', 'cd'); my @r = map { print defined(builtin::blessed($_)) ? 1 : 0, defined(builtin::reftype($_)) ? 1 : 0; $_ .= '!'; $_ } @a; print "[@r][@a]\n";
