my %h = (a => 'abab'); for my $e (values %h) { $e =~ /b/g; print "[", pos($e), "]" } print "[", pos($h{a}) // 'u', "]\n";
