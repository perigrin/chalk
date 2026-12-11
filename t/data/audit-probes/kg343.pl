our $g; my @a = ('xa', 'xb'); for $g (@a) { my @l = ($g =~ s/x/y/r); print scalar(@l), "[@l]" } print "[@a]\n";
