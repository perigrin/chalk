sub g { while (my $x = shift) { $x =~ tr/a-z/A-Z/; print "[$x]" } } my @a = ('ab', 'cd'); g(@a); print "[@a]\n";
