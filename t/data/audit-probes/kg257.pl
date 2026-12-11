my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { for my $f ($e) { $f .= '!' } print "[$e]"; } print "[@a @b]\n";
