my %h = (a => 'ab', b => 'cd'); for (@h{qw(a b)}) { { local $_ = 'z'; print "<$_>" } $_ .= '!'; print "[$_]" } print "[$h{a}$h{b}]\n";
