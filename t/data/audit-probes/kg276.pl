my @a = ('ab', 'cd'); for my $e (@a) { open my $fh, '<', \"zz"; read $fh, $e, 1, 2; print "[$e]"; } print "[@a]\n";
