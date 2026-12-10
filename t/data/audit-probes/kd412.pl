my %h = (k => 'ab'); my $x; for my $e ($x = $h{k}) { $e .= 'z'; if ($x eq 'abz') { print "y\n" } else { print "n\n" } }
