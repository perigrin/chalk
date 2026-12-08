my @a = (1, 2, 3); my %idx; @idx{@a} = (0 .. $#a); $a[0] = 'z'; print join(',', map { "$_$idx{$_}" } sort keys %idx), "\n";
