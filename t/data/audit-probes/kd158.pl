my @a = (1, 2); my $r = \$a[0]; @a = reverse @a; print "$$r @a\n";
