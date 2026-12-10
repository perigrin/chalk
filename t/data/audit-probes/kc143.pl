my @a = (1, 2, 3); my $s = join '-', map { $_ * 2 } @a; my $t = sprintf '%s/%s', @a[1, 2]; print "$s $t\n";
