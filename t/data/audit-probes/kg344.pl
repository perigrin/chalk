my @a = ('xa', 'xb'); for (@a) { my @l = (s/x/y/r); print scalar(@l), "[@l]" } print "[@a]\n";
