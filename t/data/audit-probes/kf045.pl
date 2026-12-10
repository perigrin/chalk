my @a = ('abab'); for my $e (reverse @a) { $e =~ /b/g; print "[", pos($e), "]" } print "[", pos($a[0]) // 'u', "]\n";
