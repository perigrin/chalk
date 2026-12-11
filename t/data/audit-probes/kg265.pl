use experimental 'refaliasing'; my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { \my $x = \$e; $x .= '!'; print "[$e]"; } print "[$h{a}$h{b}]\n";
