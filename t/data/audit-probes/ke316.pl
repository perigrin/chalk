sub f { return ('ab', 'cd') } for my ($p, $q) (f()) { $p =~ s/./X/; print "$p$q\n" }
