my %h = (a => 'ab', b => 'cd'); my @r = grep { eval { die [$_] }; print "<$@->[0]>"; $_ .= '!'; 1 } @h{qw(a b)}; print "[@r][$h{a}$h{b}]\n";
