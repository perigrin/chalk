my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { my $r = \$e; print "<$e>"; my $t = 1; $t++; $$r = "z$t"; print "[$e]"; } print "[$h{a}$h{b}]\n";
