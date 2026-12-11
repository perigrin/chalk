sub g { $_ .= '!' } my %h = (a => 'ab', b => 'cd'); for (@h{qw(a b)}) { g(); print "[$_]" } print "[$h{a}$h{b}]\n";
