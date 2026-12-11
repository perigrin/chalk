my %h = (a => 'ab', b => 'cd'); printf "<%s>", $_ for @h{qw(a b)}; $_ .= '!' for @h{qw(a b)}; print "[$h{a}$h{b}]\n";
