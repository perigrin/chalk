my @a = (1); my $r = \$a[3]; print scalar(@a), "\n"; $$r = 4; print "@a[0, 3]\n";
