my @a = qw(a b c); my $j = join('-', @a); push @a, 'd'; print "$j ", join('-', @a), "\n";
