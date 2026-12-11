open my $fh, '<', \"abcdef" or die; my @a = ('v', 'w'); read($fh, $a[1], 3); print "[@a]\n";
