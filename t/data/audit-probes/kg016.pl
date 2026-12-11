my %h = (a => 'ab', b => 'cd'); my @r = grep { eval { die "<$_>\n" }; print $@ =~ s/\n//r; $_ .= '!'; 1 } @h{qw(a b)}; print "[@r][$h{a}$h{b}]\n";
