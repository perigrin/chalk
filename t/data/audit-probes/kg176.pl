sub g { $_[0] .= '!'; 1 } sub h { "<$_[0]|$_[1]>" } my %k = (a => 'ab', b => 'cd'); for my $e (@k{qw(a b)}) { print h($e, g($e)); print "[$e]" } print "[$k{a}$k{b}]\n";
