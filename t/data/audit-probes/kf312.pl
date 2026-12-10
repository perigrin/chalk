sub g { $_[0] .= '!' } my @t = ('ab', 'cd'); g($_) for @t[0, 1]; print "[@t]\n";
