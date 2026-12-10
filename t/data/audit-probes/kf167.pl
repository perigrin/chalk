sub g { my $r = \$_[0]; $$r .= '!' } my @a = ('ab'); for my $e (@a) { g($e); print "[$e]" } print "[@a]\n";
