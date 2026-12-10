my @a = ('ab', 'cd'); my $s = sprintf '%s %s', map { s/./X/r } @a; print "$s @a\n";
