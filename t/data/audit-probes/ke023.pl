our %H = (k => 'ab'); sub h { local $H{k} = 'cd'; for my $e ($H{k}) { $e .= 'z'; print "$H{k} " } } h(); print "$H{k}\n";
