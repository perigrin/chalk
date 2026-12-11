open my $fh, '<', \"abcdef" or die; my @a = ('p', 'q'); for my $e (@a) { read($fh, $e, 2); print "[$e]" } print "[@a]\n";
