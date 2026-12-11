sub g { $_[0] .= '!'; 1 } sub h { "<$_[0]|$_[1]>" } my @a = ('ab', 'cd'); for my $e (@a) { print h($e, g($e)); print "[$e]" } print "[@a]\n";
