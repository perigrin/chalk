my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; print unpack("A*", pack("A*", $e)); print "[$e]" } print "[@a]\n";
