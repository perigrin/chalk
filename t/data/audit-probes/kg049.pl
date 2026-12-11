my @a = ('ab', 'cd'); for my $e (@a) { print unpack("A*", pack("A*", $e)); $e .= '!'; print "[$e]" } print "[@a]\n";
