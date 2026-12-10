my @a = (1, 2); my $s = join ',', map { $_ * 10 } @a, (map { $_++ } @a); print "$s @a\n";
