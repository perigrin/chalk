my @a = (1, 2); my $r = \$a[0]; @a = (9, 8); print "$$r @a\n";
