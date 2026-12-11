my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { open my $fh, '<', \"zz"; read $fh, $e, 1, 2; print "[$e]"; } print "[@a @b]\n";
