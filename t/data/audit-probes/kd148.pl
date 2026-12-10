my @a = ('a', 'b'); my $r = \$a[0]; @a = ('x'); print "$$r $a[0]\n";
