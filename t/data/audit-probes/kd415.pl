my %h = (k => 'ab'); my $x; my $r = \$x; for my $e ($x = $h{k}) { $e .= 'z'; print "$$r\n" }
