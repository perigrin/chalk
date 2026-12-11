sub g { $_ .= '!' } my %h = (a => 'ab', b => 'cd'); my @o = map { g(); $_ } @h{qw(a b)}; print "[@o][$h{a}$h{b}]\n";
