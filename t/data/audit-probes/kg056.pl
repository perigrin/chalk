my %h = (a => 'ab', b => 'cd'); my @r = grep { print unpack("A*", pack("A*", $_)); $_ .= '!'; 1 } @h{qw(a b)}; print "[@r][$h{a}$h{b}]\n";
