my %h = (a => 'ab', b => 'cd'); my @o = map { s/./X/; $_ } @h{qw(a b)}; print "[@o][$h{a}$h{b}]\n";
