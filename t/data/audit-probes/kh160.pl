open my $fh, '<', \"abcdef" or die; my @a = ('p', 'q'); my @o = map { read($fh, $_, 1); $_ } @a; print "[@o][@a]\n";
