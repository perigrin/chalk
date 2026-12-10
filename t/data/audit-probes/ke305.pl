my @a = ('ab', 'cd'); my $s = join '', map { $_ .= 'z' } @a; print "$s @a\n";
