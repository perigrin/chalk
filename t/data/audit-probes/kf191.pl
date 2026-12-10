my %h = (a => 'ab', b => 'cd'); my @o = map { tr/a-z/A-Z/; $_ } @h{qw(a b)}; print "[@o][$h{a}$h{b}]\n";
