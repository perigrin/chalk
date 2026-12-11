my @n = (5, 6); my @a = (0, 1); for my $e (@a) { printf "<%s=%s>", $e, $n[$e]; $e += 10; print "[$e]" } print "[@a]\n";
