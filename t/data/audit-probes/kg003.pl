my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { print defined(builtin::blessed($e)) ? 1 : 0, defined(builtin::reftype($e)) ? 1 : 0; $e .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
