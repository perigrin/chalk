my %h = (k => ' ab '); for (my $x = $h{k}) { s/^\s+//; s/\s+$//; print "[$x]" } print "[$h{k}]\n";
