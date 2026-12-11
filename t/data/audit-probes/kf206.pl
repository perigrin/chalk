sub g { $_[0] .= '!' } my %h = (a => 'ab', b => 'cd'); my @o = map { g($_); $_ } @h{qw(a b)}; print "[@o][$h{a}$h{b}]\n";
