sub f { return ('ab', 'cd') } my @r; for my $e (f()) { push @r, \$e } ${$r[0]} .= '!'; print "[${$r[0]} ${$r[1]}]\n";
