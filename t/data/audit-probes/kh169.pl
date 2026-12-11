open my $fh, '<', \"abcdef" or die; sub rd { read($fh, $_[0], 2) } my $b = 'v'; rd($b); print "[$b]\n";
