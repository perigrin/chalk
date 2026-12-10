sub f { return ('abab', 'cdcd') } for my $e (f()) { $e =~ /b/g; print "[", pos($e), "]" } print "\n";
