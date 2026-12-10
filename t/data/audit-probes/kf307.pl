sub g { $_[0] .= '!' } my %h = (a => 'ab', b => 'cd'); my @o = grep { g($_); 1 } @h{qw(a b)}; print "[@o][$h{a}$h{b}]\n";
