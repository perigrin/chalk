{ local $@ = "keep"; eval { 1 }; print "[$@]" } print "[$@]\n";
