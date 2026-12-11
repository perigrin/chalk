my %h = (a => 'x', b => 'y'); my @s = sort { $b .= '.' unless $b =~ /\./; $a cmp $b } @h{qw(a b)}; print "[$h{a}$h{b}][@s]\n";
