sub g { $_[0] .= '!'; $_[0] } sub h { "<$_[0]>" } sub f { return ('ab', 'cd') } for my $e (f()) { print h(g($e)); print "[$e]" } print "\n";
