my %h = (k => 'ab'); sub f { my $x = $_[0]; $_[0] .= 'y'; $x } print f($h{k}), " $h{k}\n";
