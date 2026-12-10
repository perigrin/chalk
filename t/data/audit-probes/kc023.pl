my @a = (1, 2); my $r = \$a[0]; (my $x = $a[0]) += 5; print "$x @a $$r\n";
