my @a = (1, 2); my $r = \$a[0]; $#a = -1; $$r .= 'z'; print "$$r ", scalar(@a), "\n";
