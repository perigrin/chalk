open my $fh, '<', \"abcdef" or die; my @a = ('p', 'q'); for (@a) { read($fh, $_, 2); print "[$_]" } print "[@a]\n";
