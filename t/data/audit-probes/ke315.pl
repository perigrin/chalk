my @a = ('ab', 'cd'); for my ($p, $q) (@a) { $p .= 'z'; print "$p$q @a\n" }
