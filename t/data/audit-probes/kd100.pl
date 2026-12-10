my @a = (1 .. 3); my $r = \$a[0]; splice @a, 0, 1, 'n'; print "$$r @a\n";
