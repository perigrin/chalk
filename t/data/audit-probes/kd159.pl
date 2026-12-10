my @a = (1, 2); my $r = \$a[0]; $_ = 'z' for @a; print "$$r\n";
