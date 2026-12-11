sub g { $_[0] .= '!'; $_[0] } sub h { "<$_[0]>" } my @a = ('ab', 'cd'); for my $e (@a) { print h(g($e)); print "[$e]" } print "[@a]\n";
