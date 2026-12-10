my %h = (a => 'ab', b => 'cd'); for (@h{qw(a b)}) { s/./X/ } print "$h{a}$h{b}\n";
