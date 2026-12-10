my @a = ('b', 'a'); my @o = sort { my $x = $a; $x =~ s/./X/; $a cmp $b } @a; print "[@o][@a]\n";
