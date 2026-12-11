my @a = ('ab', 'cd'); for my $e (@a) { $e =~ /./g; print pos($e) } print "[", pos($a[0]) // 'u', "]\n";
