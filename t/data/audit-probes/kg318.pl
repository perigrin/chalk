my %h = (a => 'ab', b => 'cd'); my @r; for my $e (@h{qw(a b)}) { push @r, \$e } ${$r[0]} .= '!'; print "[$h{a}$h{b}]\n";
