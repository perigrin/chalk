my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my $r = \$e; $$r .= '!'; print "[$e]" } print "[$h{a}$h{b}]\n";
