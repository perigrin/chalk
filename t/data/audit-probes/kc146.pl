my @a = (1, 2); my $s = "@a" . (push @a, 3) . "@a"; print "$s\n";
