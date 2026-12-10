our %H = (k => 'ab'); sub g { print "$H{k} " } sub h { local $H{k} = 'cd'; g(); for my $e ($H{k}) { $e .= 'z'; g() } } h(); g(); print "\n";
