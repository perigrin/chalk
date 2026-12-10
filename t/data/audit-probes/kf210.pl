my @a = ('ab', 'cd'); my @o = sort { ($a =~ s/z//r) cmp ($b =~ s/z//r) } @a; print "[@o][@a]\n";
