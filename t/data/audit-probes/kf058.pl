sub g { $_[0] =~ tr/a/A/ } my @a = ('ab', 'cd'); for my $e (reverse @a) { g($e); print "[$e]" } print "[@a]\n";
