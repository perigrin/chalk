my %h = (k => 'ab'); sub f { my $x = shift; $x .= 'z'; $x } print f($h{k}), " $h{k}\n";
