my %h = (k => 'ab'); sub f { my ($x) = @_; $x =~ s/a/A/; $x } print f($h{k}), " $h{k}\n";
