my @o; my %h = (a => 'ab', b => 'cd'); my @r = grep { push @o, $_; print "<@o>"; $_ .= '!'; 1 } @h{qw(a b)}; print "[@r][$h{a}$h{b}]\n";
