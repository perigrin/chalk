open my $fh, '<', \"abcdef" or die; my @a = ('p', 'q'); my $n = grep { read($fh, $_, 1) } @a; print "[$n][@a]\n";
