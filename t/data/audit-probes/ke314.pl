my @a = ('ab', 'cd'); for my ($p, $q) (@a) { $p =~ s/./X/; $q =~ tr/a-z/A-Z/; print "$p$q @a\n" }
