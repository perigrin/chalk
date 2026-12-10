sub g { my $x = shift; $x =~ s/a/A/; print "[$x]"; $_[0] =~ s/c/C/ if @_ } my @a = ('ab', 'cd'); g(@a); print "[@a]\n";
