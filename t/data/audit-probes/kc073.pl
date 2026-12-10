my @a = (1, 2); my $r = \$a[1]; $#a = 0; $$r = 9; print scalar(@a), " $$r\n";
