open my $fh, '<', \"abc" or die; my $c = getc($fh); print "[$c]"; seek($fh, 0, 0); print tell($fh); my $d = getc($fh); print "[$d]\n";
