my @a = ('ab'); my @b = ('cd'); my @r; for my $e (@a, @b) { push @r, \$e } ${$r[1]} .= '!'; print "[@a @b]\n";
