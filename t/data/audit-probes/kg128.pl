my %h = (a => 'ab', b => 'cd'); my @r = grep { my $s = sprintf("<%vd>", $_); print $s; $_ .= '!'; 1 } @h{qw(a b)}; print "[@r][$h{a}$h{b}]\n";
