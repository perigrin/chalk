my %h = (a => 'ab', b => 'cd'); my @r = grep { printf "<%s|%s>", $_, $_; $_ .= '!'; 1 } @h{qw(a b)}; print "[@r][$h{a}$h{b}]\n";
