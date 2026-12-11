my @a = (7, 8); my $i = 0; for my $e (@a) { my $s = sprintf("a%n", $a[$i++]); print "[$e]" } print "[@a]\n";
