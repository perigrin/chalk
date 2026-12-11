my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { print unpack("A*", pack("A*", $e)); $e .= '!'; print "[$e]" } print "[@a @b]\n";
