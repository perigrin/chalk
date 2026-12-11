my @a = (3, 4); for my $e (@a) { my $s = sprintf("<%*s>", $e, 'x'); $e++; print "$s[$e]" } print "[@a]\n";
