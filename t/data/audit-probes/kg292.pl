our $e; sub g { $e .= '!' } my %h = (a => 'ab', b => 'cd'); for $e (@h{qw(a b)}) { g(); print "[$e]" } print "[$h{a}$h{b}]\n";
