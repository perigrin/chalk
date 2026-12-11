my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { $e .= '!'; print defined(builtin::blessed($e)) ? 1 : 0, defined(builtin::reftype($e)) ? 1 : 0; print "[$e]" } print "[$h{a}$h{b}]\n";
