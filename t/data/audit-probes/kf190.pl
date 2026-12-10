my %h = (a => 'ab', b => 'cd'); my @o = map { $_ .= '!'; $_ } @h{qw(a b)}; print "[@o][$h{a}$h{b}]\n";
