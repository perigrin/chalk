my %h = (a => 'ab', b => 'cd'); my $n = grep { $_ .= '!'; 1 } @h{qw(a b)}; print "[$n][$h{a}$h{b}]\n";
